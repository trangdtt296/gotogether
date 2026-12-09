"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import dynamic from "next/dynamic";
import { useRouter } from "next/navigation";
import { useRef, useState } from "react";
import { Controller, useForm, useWatch } from "react-hook-form";
import { FormRootError } from "@/components/form";
import { UnsavedChangesGuard } from "@/components/feedback/UnsavedChanges/UnsavedChanges";
import { PageHeader } from "@/components/layout";
import {
  Banner,
  Button,
  Card,
  Input,
  RadioGroup,
  Select,
  Skeleton,
  Textarea,
  toast,
  fieldStyles,
} from "@/components/ui";
import { api, unwrap } from "@/lib/api/client";
import { applyApiErrorToForm } from "@/lib/form/api-error-to-form";
import { ApiError } from "@/lib/http";
import { cityQueryKeys } from "@/features/cities/types";
import { MISSION_MSG, missionMsg } from "@/features/missions/messages";
import {
  DESCRIPTION_MAX,
  DESCRIPTION_MIN,
  IMAGE_TYPES,
  TITLE_MAX,
  TITLE_MIN,
  missionImageSrc,
  missionQueryKeys,
  type MissionDetail,
  type MissionEditorOptions,
} from "@/features/missions/types";
import { PlaceSearchBox } from "./PlaceSearchBox";
import styles from "./missions.module.css";

const MissionLocationMap = dynamic(() => import("./MissionLocationMap"), {
  ssr: false,
  loading: () => <Skeleton height="100%" />,
});

interface FormValues {
  title: string;
  description: string;
  cityId: string;
  type: "SINGLE_POINT" | "CITY_FREE";
  latitude: number | null;
  longitude: number | null;
  radiusM: string;
  address: string;
  difficulty: "EASY" | "MEDIUM" | "HARD";
  imageKey: string | null;
  imageUrl: string | null;
}

const FIELDS = [
  "title",
  "description",
  "cityId",
  "type",
  "latitude",
  "radiusM",
  "address",
  "difficulty",
  "imageKey",
] as const;

/** Tên ô backend trả (`errors[].field`) → tên ô của form. */
const SERVER_FIELD: Record<string, string> = { location: "latitude", image: "imageKey" };

const LOCKED_REASON = "Nhiệm vụ đã lên lịch hoặc đang phát hành, không đổi được.";
const MAX_IMAGE_BYTES = 10 * 1024 * 1024;

function toValues(m: MissionDetail | undefined, defaultRadius: number): FormValues {
  return {
    title: m?.title ?? "",
    description: m?.description ?? "",
    cityId: m ? String(m.cityId) : "",
    type: m?.type === "CITY_FREE" ? "CITY_FREE" : "SINGLE_POINT",
    latitude: m?.latitude ?? null,
    longitude: m?.longitude ?? null,
    radiusM: String(m?.radiusM ?? defaultRadius),
    address: m?.address ?? "",
    difficulty: m?.difficulty ?? "EASY",
    imageKey: m?.imageKey ?? null,
    imageUrl: m?.imageUrl ?? null,
  };
}

/**
 * ADM-04 Tạo / sửa nhiệm vụ. Hai nút lưu (AC-01 Lưu nháp, AC-02 Sẵn sàng); nhiệm vụ đã lên lịch /
 * phát hành chỉ sửa được tên, mô tả, ảnh (BR-03, A2) và có một nút Lưu; nhiệm vụ lưu trữ chỉ xem.
 */
export function MissionEditorScreen({ missionId }: { missionId?: number }) {
  const queryClient = useQueryClient();

  const options = useQuery({
    queryKey: missionQueryKeys.options,
    queryFn: () => unwrap(api.GET("/admin/missions/options")),
    staleTime: Infinity,
  });
  const mission = useQuery({
    queryKey: missionQueryKeys.detail(missionId ?? 0),
    queryFn: () =>
      unwrap(api.GET("/admin/missions/{id}", { params: { path: { id: missionId! } } })),
    enabled: missionId !== undefined,
    refetchOnWindowFocus: false,
  });

  const failed = (missionId !== undefined && mission.error) || options.error;
  if (failed) {
    const gone = failed instanceof ApiError && failed.status === 404;
    return (
      <Banner
        tone="danger"
        action={
          gone ? undefined : (
            <Button
              variant="secondary"
              onClick={() => {
                void options.refetch();
                void mission.refetch();
              }}
            >
              Thử lại
            </Button>
          )
        }
      >
        {gone
          ? "Không tìm thấy nhiệm vụ."
          : failed instanceof ApiError
            ? (failed.displayMessage ?? "Không tải được dữ liệu.")
            : "Không tải được dữ liệu."}
      </Banner>
    );
  }
  if (!options.data || (missionId !== undefined && !mission.data)) {
    return (
      <div aria-busy>
        <Skeleton width={260} height={28} />
        <Skeleton height={520} />
      </div>
    );
  }
  return (
    <Editor
      key={mission.data?.id ?? "new"}
      mission={mission.data}
      options={options.data}
      onSaved={(saved) => {
        queryClient.setQueryData(missionQueryKeys.detail(saved.id), saved);
        void queryClient.invalidateQueries({ queryKey: missionQueryKeys.all });
      }}
    />
  );
}

function Editor({
  mission,
  options,
  onSaved,
}: {
  mission: MissionDetail | undefined;
  options: MissionEditorOptions;
  onSaved: (saved: MissionDetail) => void;
}) {
  const router = useRouter();
  const form = useForm<FormValues>({ defaultValues: toValues(mission, options.defaultRadiusM) });
  const { control, register, setValue, setError, clearErrors } = form;
  const errors = form.formState.errors;

  const readOnly = mission?.readOnly ?? false;
  const locked = mission?.rulesLocked ?? false; // BR-03
  const rulesDisabled = readOnly || locked;

  const title = useWatch({ control, name: "title" });
  const description = useWatch({ control, name: "description" });
  const type = useWatch({ control, name: "type" });
  const cityId = useWatch({ control, name: "cityId" });
  const latitude = useWatch({ control, name: "latitude" });
  const longitude = useWatch({ control, name: "longitude" });
  const radiusRaw = useWatch({ control, name: "radiusM" });
  const imageKey = useWatch({ control, name: "imageKey" });
  const imageUrl = useWatch({ control, name: "imageUrl" });
  const radius = Number(radiusRaw);
  const point = latitude !== null && longitude !== null ? { latitude, longitude } : null;

  const cities = useQuery({
    queryKey: cityQueryKeys.list,
    queryFn: () => unwrap(api.GET("/admin/cities")),
  });
  const city = useQuery({
    queryKey: cityQueryKeys.detail(Number(cityId) || 0),
    queryFn: () =>
      unwrap(api.GET("/admin/cities/{id}", { params: { path: { id: Number(cityId) } } })),
    enabled: Boolean(cityId),
  });

  const [focus, setFocus] = useState<{ latitude: number; longitude: number; key: number } | null>(
    null,
  );
  // Kết quả tìm kiếm chỉ là đường / khu vực: nhắc admin bấm lại vào đúng cửa quán
  const [approximate, setApproximate] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [dragging, setDragging] = useState(false);
  const fileInput = useRef<HTMLInputElement>(null);
  // Sau khi lưu xong thì form sạch, rời trang không hỏi lại
  const [saved, setSaved] = useState(false);

  const save = useMutation({
    mutationFn: (input: { values: FormValues; status: "DRAFT" | "READY" }) => {
      const v = input.values;
      const single = v.type === "SINGLE_POINT";
      const body = {
        title: v.title,
        description: v.description,
        cityId: Number(v.cityId) || undefined,
        type: v.type,
        latitude: single ? v.latitude : null,
        longitude: single ? v.longitude : null,
        radiusM: single ? Number(v.radiusM) : null,
        address: single ? v.address : null,
        difficulty: v.difficulty,
        imageKey: v.imageKey,
        status: input.status,
      };
      return mission
        ? unwrap(api.PUT("/admin/missions/{id}", { params: { path: { id: mission.id } }, body }))
        : unwrap(api.POST("/admin/missions", { body }));
    },
    onSuccess: (result) => {
      onSaved(result);
      setSaved(true);
      toast({ tone: "success", title: missionMsg("saved", { "mã nhiệm vụ": result.code }) });
      router.push("/missions"); // màn tiếp theo: ADM-03
    },
    onError: (error) => {
      if (!(error instanceof ApiError)) return;
      // MSG-A04-01 / MSG-A04-02: lỗi dưới từng ô (ô địa điểm / ảnh có tên khác ở form)
      const mapped = new ApiError(
        error.status,
        error.code,
        error.detail,
        error.requestId,
        error.params,
        (error.params.errors && Array.isArray(error.params.errors)
          ? (error.params.errors as { field: string; message: string }[])
          : error.fieldErrors
        ).map((e) => ({ field: SERVER_FIELD[e.field] ?? e.field, message: e.message })),
      );
      applyApiErrorToForm(mapped, setError, {
        fields: FIELDS,
        codeToField: { [MISSION_MSG.outsideCity]: "latitude" },
      });
    },
  });

  /** Kiểm tra nhanh để người dùng sửa ngay; máy chủ vẫn kiểm tra lại (V-01..V-04). */
  const validate = (v: FormValues, status: "DRAFT" | "READY"): boolean => {
    clearErrors();
    let ok = true;
    const fail = (name: (typeof FIELDS)[number], message: string) => {
      setError(name, { type: "validate", message }, { shouldFocus: ok });
      ok = false;
    };
    const title = v.title.trim();
    const description = v.description.trim();
    if (!title) fail("title", "Nhập tên nhiệm vụ.");
    else if (title.length > TITLE_MAX || (status === "READY" && title.length < TITLE_MIN))
      fail("title", `Tên nhiệm vụ ${TITLE_MIN}–${TITLE_MAX} ký tự.`);
    if (
      description.length > DESCRIPTION_MAX ||
      (status === "READY" && description.length < DESCRIPTION_MIN)
    )
      fail("description", `Mô tả ${DESCRIPTION_MIN}–${DESCRIPTION_MAX} ký tự.`);
    if (!v.cityId) fail("cityId", "Chọn thành phố.");
    if (v.type === "SINGLE_POINT") {
      const r = Number(v.radiusM);
      if (!Number.isInteger(r) || r < options.minRadiusM || r > options.maxRadiusM)
        fail("radiusM", `Bán kính ${options.minRadiusM}–${options.maxRadiusM} m.`);
      if (status === "READY" && v.latitude === null) fail("latitude", "Chọn địa điểm trên bản đồ.");
    }
    return ok;
  };

  const submit = (status: "DRAFT" | "READY") => {
    const values = form.getValues();
    if (validate(values, status)) save.mutate({ values, status });
  };

  const uploadImage = async (file: File) => {
    clearErrors("imageKey");
    // V-04: JPG / PNG ≤ 10 MB
    if (!(IMAGE_TYPES as readonly string[]).includes(file.type) || file.size > MAX_IMAGE_BYTES) {
      setError("imageKey", { type: "validate", message: "Ảnh JPG hoặc PNG, tối đa 10 MB." });
      return;
    }
    setUploading(true);
    try {
      const result = await unwrap(
        api.POST("/admin/missions/images", {
          body: { file: "" },
          bodySerializer: () => {
            const data = new FormData();
            data.append("file", file);
            return data;
          },
        }),
      );
      setValue("imageKey", result.key, { shouldDirty: true });
      setValue("imageUrl", result.url ?? null, { shouldDirty: true });
    } catch (error) {
      if (error instanceof ApiError) {
        const message = error.fieldErrors[0]?.message ?? error.displayMessage;
        setError("imageKey", { type: "server", message: message ?? "Không tải được ảnh." });
      } else {
        toast({ tone: "danger", title: "Không tải được ảnh. Kiểm tra mạng rồi thử lại." });
      }
    } finally {
      setUploading(false);
    }
  };

  const src = missionImageSrc(imageKey, imageUrl);
  const statusLabel = mission ? STATUS_TEXT[mission.status] : "Mới";
  const busy = save.isPending || uploading;

  return (
    <div className={styles.editorPage}>
      <PageHeader
        title={mission ? `${mission.code} · Sửa nhiệm vụ` : "Tạo nhiệm vụ"}
        description={mission ? statusLabel : undefined}
        actions={
          readOnly ? (
            <Button variant="secondary" onClick={() => router.push("/missions")}>
              Quay lại
            </Button>
          ) : (
            <>
              <Button variant="secondary" onClick={() => router.push("/missions")} disabled={busy}>
                Hủy
              </Button>
              {locked ? (
                <Button onClick={() => submit("READY")} loading={save.isPending} disabled={busy}>
                  Lưu
                </Button>
              ) : (
                <>
                  <Button variant="secondary" onClick={() => submit("DRAFT")} disabled={busy}>
                    Lưu nháp
                  </Button>
                  <Button onClick={() => submit("READY")} loading={save.isPending} disabled={busy}>
                    Lưu và đánh dấu Sẵn sàng
                  </Button>
                </>
              )}
            </>
          )
        }
      />

      {readOnly && <Banner tone="info">{missionMsg("archivedInfo")}</Banner>}
      {locked && <Banner tone="info">{missionMsg("lockedInfo")}</Banner>}
      <FormRootError errors={errors} />

      <form className={styles.editorGrid} noValidate onSubmit={(e) => e.preventDefault()}>
        <div className={styles.editorColumn}>
          <Card title="Nội dung">
            <div className={styles.fields}>
              <Input
                label="Tên nhiệm vụ"
                required
                maxLength={TITLE_MAX}
                readOnly={readOnly}
                hint={`${TITLE_MIN}–${TITLE_MAX} ký tự · ${title.length}/${TITLE_MAX}`}
                error={errors.title?.message}
                {...register("title")}
              />
              <Textarea
                label="Mô tả"
                required
                rows={5}
                maxLength={DESCRIPTION_MAX}
                readOnly={readOnly}
                hint={`${DESCRIPTION_MIN}–${DESCRIPTION_MAX} ký tự · ${description.length}/${DESCRIPTION_MAX}`}
                error={errors.description?.message}
                {...register("description")}
              />
              <div className={styles.fieldRow}>
                <Controller
                  control={control}
                  name="cityId"
                  render={({ field }) => (
                    <Select
                      label="Thành phố"
                      required
                      placeholder={cities.isPending ? "Đang tải…" : "Chọn thành phố"}
                      error={errors.cityId?.message}
                      lockedReason={
                        mission && (rulesDisabled || mission.status !== "DRAFT")
                          ? readOnly
                            ? undefined
                            : locked
                              ? LOCKED_REASON
                              : undefined
                          : undefined
                      }
                      options={(cities.data ?? []).map((c) => ({
                        value: String(c.id),
                        label: c.name,
                      }))}
                      ref={field.ref}
                      value={field.value}
                      onBlur={field.onBlur}
                      disabled={readOnly}
                      onValueChange={(v) => {
                        field.onChange(v);
                        // Đổi thành phố thì điểm cũ có thể nằm ngoài vùng mới
                        setValue("latitude", null, { shouldDirty: true });
                        setValue("longitude", null, { shouldDirty: true });
                      }}
                    />
                  )}
                />
                <div className={fieldStyles.field}>
                  <span className={fieldStyles.label}>Loại</span>
                  <Controller
                    control={control}
                    name="type"
                    render={({ field }) => (
                      <RadioGroup
                        aria-label="Loại nhiệm vụ"
                        orientation="horizontal"
                        value={field.value}
                        onValueChange={(v) => field.onChange(v)}
                        options={[
                          { value: "SINGLE_POINT", label: "Một điểm", disabled: rulesDisabled },
                          {
                            value: "CITY_FREE",
                            label: "Tự do trong thành phố",
                            disabled: rulesDisabled,
                          },
                        ]}
                      />
                    )}
                  />
                </div>
              </div>
            </div>
          </Card>

          <Card title="Độ khó">
            <div className={styles.fields}>
              <Controller
                control={control}
                name="difficulty"
                render={({ field }) => (
                  <RadioGroup
                    aria-label="Độ khó"
                    orientation="horizontal"
                    value={field.value}
                    onValueChange={(v) => field.onChange(v)}
                    options={[
                      {
                        value: "EASY",
                        label: `Dễ +${options.pointsEasy}`,
                        disabled: rulesDisabled,
                      },
                      {
                        value: "MEDIUM",
                        label: `Vừa +${options.pointsMedium}`,
                        disabled: rulesDisabled,
                      },
                      {
                        value: "HARD",
                        label: `Khó +${options.pointsHard}`,
                        disabled: rulesDisabled,
                      },
                    ]}
                  />
                )}
              />
              {locked && <p className={styles.note}>{LOCKED_REASON}</p>}
            </div>
          </Card>

          <Card title="Ảnh minh họa">
            <div className={styles.fields}>
              <input
                ref={fileInput}
                type="file"
                hidden
                accept="image/jpeg,image/png"
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  e.target.value = "";
                  if (file) void uploadImage(file);
                }}
              />
              <div
                className={styles.dropzone}
                data-dragging={dragging || undefined}
                data-invalid={errors.imageKey ? true : undefined}
                onDragOver={(e) => {
                  if (readOnly) return;
                  e.preventDefault();
                  setDragging(true);
                }}
                onDragLeave={() => setDragging(false)}
                onDrop={(e) => {
                  e.preventDefault();
                  setDragging(false);
                  const file = e.dataTransfer.files[0];
                  if (file && !readOnly) void uploadImage(file);
                }}
              >
                {src ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img src={src} alt="Ảnh minh họa nhiệm vụ" className={styles.preview} />
                ) : (
                  <p className={styles.dropHint}>
                    Kéo thả hoặc bấm để tải ảnh (JPG, PNG, tối đa 10 MB)
                  </p>
                )}
                {!readOnly && (
                  <div className={styles.dropActions}>
                    <Button
                      variant="secondary"
                      loading={uploading}
                      onClick={() => fileInput.current?.click()}
                    >
                      {src ? "Đổi ảnh" : "Chọn ảnh"}
                    </Button>
                    {src && (
                      <Button
                        variant="secondary"
                        onClick={() => {
                          setValue("imageKey", null, { shouldDirty: true });
                          setValue("imageUrl", null, { shouldDirty: true });
                        }}
                      >
                        Bỏ ảnh
                      </Button>
                    )}
                  </div>
                )}
              </div>
              {errors.imageKey?.message && (
                <span className={fieldStyles.error} role="alert">
                  {errors.imageKey.message}
                </span>
              )}
            </div>
          </Card>
        </div>

        <div className={styles.editorColumn}>
          {type === "SINGLE_POINT" ? (
            <Card title="Địa điểm và bán kính">
              <div className={styles.fields}>
                <PlaceSearchBox
                  cityId={Number(cityId) || undefined}
                  disabled={rulesDisabled}
                  onPick={(p) => {
                    clearErrors("latitude");
                    setValue("latitude", Number(p.latitude.toFixed(6)), { shouldDirty: true });
                    setValue("longitude", Number(p.longitude.toFixed(6)), { shouldDirty: true });
                    setValue("address", p.label, { shouldDirty: true });
                    setApproximate(p.approximate);
                    setFocus({ latitude: p.latitude, longitude: p.longitude, key: Date.now() });
                  }}
                />
                <div className={styles.mapFrame} data-invalid={errors.latitude ? true : undefined}>
                  {cityId ? (
                    <MissionLocationMap
                      boundary={city.data?.boundary ?? null}
                      point={point}
                      radiusM={
                        Number.isFinite(radius) && radius > 0 ? radius : options.defaultRadiusM
                      }
                      disabled={rulesDisabled}
                      focus={focus}
                      label="Bản đồ chọn địa điểm nhiệm vụ"
                      onPick={(p) => {
                        setApproximate(false);
                        clearErrors("latitude");
                        setValue("latitude", Number(p.latitude.toFixed(6)), { shouldDirty: true });
                        setValue("longitude", Number(p.longitude.toFixed(6)), {
                          shouldDirty: true,
                        });
                      }}
                    />
                  ) : (
                    <p className={styles.mapEmpty}>Chọn thành phố để chọn địa điểm trên bản đồ.</p>
                  )}
                </div>
                {errors.latitude?.message ? (
                  <span className={fieldStyles.error} role="alert">
                    {errors.latitude.message}
                  </span>
                ) : (
                  <p className={styles.note}>
                    {point
                      ? `Đã chọn: ${point.latitude.toFixed(5)}, ${point.longitude.toFixed(5)}`
                      : rulesDisabled
                        ? "Chưa có địa điểm."
                        : "Bấm lên bản đồ để đặt địa điểm."}
                  </p>
                )}
                {point && approximate && !rulesDisabled && (
                  <p className={styles.warnNote} role="status">
                    Kết quả chỉ là đường hoặc khu vực nên vị trí chỉ gần đúng. Hãy bấm lại trên bản
                    đồ vào đúng cửa quán.
                  </p>
                )}
                {point && !rulesDisabled && (
                  <p className={styles.note}>
                    Người chơi phải có mặt trong vòng tròn bán kính quanh điểm ghim mới check-in
                    được. Kiểm tra điểm ghim nằm đúng quán.
                  </p>
                )}
                <Input
                  label="Tên địa điểm"
                  maxLength={255}
                  readOnly={readOnly}
                  lockedReason={locked ? LOCKED_REASON : undefined}
                  hint="Hiện ở màn chi tiết nhiệm vụ, vd tên quán và địa chỉ."
                  error={errors.address?.message}
                  {...register("address")}
                />
                <Input
                  label="Bán kính check-in (m)"
                  required
                  type="number"
                  inputMode="numeric"
                  min={options.minRadiusM}
                  max={options.maxRadiusM}
                  readOnly={readOnly}
                  lockedReason={locked ? LOCKED_REASON : undefined}
                  hint={`${options.minRadiusM}–${options.maxRadiusM} m, mặc định ${options.defaultRadiusM} m.`}
                  error={errors.radiusM?.message}
                  {...register("radiusM")}
                />
              </div>
            </Card>
          ) : (
            <Card title="Địa điểm">
              <p className={styles.note}>
                Nhiệm vụ tự do: người chơi check-in ở bất kỳ đâu trong vùng địa lý của thành phố
                (ADM-18).
              </p>
            </Card>
          )}
        </div>
      </form>

      <UnsavedChangesGuard dirty={form.formState.isDirty && !saved} />
    </div>
  );
}

const STATUS_TEXT: Record<MissionDetail["status"], string> = {
  DRAFT: "Nháp",
  READY: "Sẵn sàng",
  SCHEDULED: "Đã lên lịch",
  PUBLISHED: "Đã phát hành",
  ARCHIVED: "Lưu trữ",
};
