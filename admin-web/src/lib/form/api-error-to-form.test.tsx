import { zodResolver } from "@hookform/resolvers/zod";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { useForm } from "react-hook-form";
import { z } from "zod";
import { FormRootError } from "@/components/form";
import { Button, Input } from "@/components/ui";
import { ApiError, NetworkError } from "@/lib/http";
import { applyApiErrorToForm, FORM_ROOT_ERROR } from "./api-error-to-form";

const schema = z.object({
  name: z.string().min(1, "Nhập tên"),
  email: z.email("Email không hợp lệ"),
});
type Values = z.infer<typeof schema>;
const FIELDS = ["name", "email"] as const;

/** Form mẫu theo khuôn trong docs/conventions/web.md. */
function SampleForm({ submit }: { submit: () => Promise<void> }) {
  const { register, handleSubmit, setError, formState } = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { name: "", email: "" },
  });
  const onSubmit = handleSubmit(async () => {
    try {
      await submit();
    } catch (error) {
      applyApiErrorToForm(error, setError, {
        fields: FIELDS,
        codeToField: { "MSG-TEST-01": "email" },
      });
    }
  });
  return (
    <form onSubmit={onSubmit} noValidate>
      <Input label="Tên" {...register("name")} error={formState.errors.name?.message} />
      <Input label="Email" {...register("email")} error={formState.errors.email?.message} />
      <FormRootError errors={formState.errors} />
      <Button type="submit">Lưu</Button>
    </form>
  );
}

function fillAndSubmit() {
  fireEvent.change(screen.getByLabelText("Tên"), { target: { value: "An" } });
  fireEvent.change(screen.getByLabelText("Email"), { target: { value: "an@example.com" } });
  fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
}

describe("Khuôn form (react-hook-form + zod + applyApiErrorToForm)", () => {
  it("zod báo lỗi dưới ô và focus ô lỗi đầu tiên (Input nhận ref)", async () => {
    render(<SampleForm submit={vi.fn()} />);
    fireEvent.click(screen.getByRole("button", { name: "Lưu" }));
    expect(await screen.findByText("Nhập tên")).toBeInTheDocument();
    await waitFor(() => expect(screen.getByLabelText("Tên")).toHaveFocus());
  });

  it("lỗi theo ô của backend hiện dưới đúng ô", async () => {
    const error = new ApiError(400, undefined, "Dữ liệu không hợp lệ.", undefined, {}, [
      { field: "email", message: "Email đã được dùng" },
    ]);
    render(<SampleForm submit={() => Promise.reject(error)} />);
    fillAndSubmit();
    expect(await screen.findByText("Email đã được dùng")).toBeInTheDocument();
    expect(screen.getByLabelText("Email")).toHaveAttribute("aria-invalid", "true");
  });

  it("lỗi không thuộc ô nào hiện thành lỗi chung của form", async () => {
    const error = new ApiError(409, undefined, "Nhiệm vụ đã được phát hành.", undefined);
    render(<SampleForm submit={() => Promise.reject(error)} />);
    fillAndSubmit();
    expect(await screen.findByRole("alert")).toHaveTextContent("Nhiệm vụ đã được phát hành.");
  });
});

describe("applyApiErrorToForm", () => {
  const setup = () => {
    const setError = vi.fn();
    const apply = (error: unknown) =>
      applyApiErrorToForm<Values>(error, setError, {
        fields: FIELDS,
        codeToField: { "MSG-TEST-01": "email" },
      });
    return { setError, apply };
  };

  it("mã MSG khai báo trong codeToField gắn vào ô tương ứng", () => {
    const { setError, apply } = setup();
    expect(apply(new ApiError(409, "MSG-TEST-01", "Trùng email", undefined))).toBe(true);
    expect(setError).toHaveBeenCalledWith(
      "email",
      { type: "server", message: "Trùng email" },
      { shouldFocus: true },
    );
  });

  it("lỗi theo ô không có trong form chuyển thành lỗi chung", () => {
    const { setError, apply } = setup();
    apply(new ApiError(400, undefined, undefined, undefined, {}, [{ field: "x", message: "Sai" }]));
    expect(setError).toHaveBeenCalledWith(FORM_ROOT_ERROR, { type: "server", message: "Sai" });
  });

  it("bỏ qua mất mạng, 401, 403, 5xx (đã xử lý chung)", () => {
    const { setError, apply } = setup();
    expect(apply(new NetworkError())).toBe(false);
    expect(apply(new ApiError(401, undefined, "x", undefined))).toBe(false);
    expect(apply(new ApiError(403, undefined, "x", undefined))).toBe(false);
    expect(apply(new ApiError(503, undefined, "x", undefined))).toBe(false);
    expect(setError).not.toHaveBeenCalled();
  });
});
