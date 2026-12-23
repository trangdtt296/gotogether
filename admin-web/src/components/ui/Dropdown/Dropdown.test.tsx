import { fireEvent, render, screen } from "@testing-library/react";
import { Dropdown } from "./Dropdown";

const open = () => fireEvent.keyDown(screen.getByRole("combobox"), { key: "Enter" });

describe("Dropdown", () => {
  it("danh sách rỗng: mở ra có dòng chữ, không chọn được", async () => {
    const onValueChange = vi.fn();
    render(
      <Dropdown
        aria-label="Mùa"
        options={[]}
        value=""
        onValueChange={onValueChange}
        placeholder="Chọn mùa"
        emptyText="Chưa có mùa nào"
      />,
    );
    expect(screen.getByRole("combobox")).toHaveTextContent("Chọn mùa");

    open();
    const line = await screen.findByRole("option", { name: "Chưa có mùa nào" });
    fireEvent.click(line);
    expect(line).toHaveAttribute("aria-disabled", "true");
    expect(onValueChange).not.toHaveBeenCalled();
  });

  it("có mục thì không hiện dòng chữ rỗng", async () => {
    render(
      <Dropdown
        aria-label="Mùa"
        options={[{ value: "1", label: "Mùa 1" }]}
        value=""
        onValueChange={vi.fn()}
      />,
    );
    open();
    expect(await screen.findByRole("option", { name: "Mùa 1" })).toBeInTheDocument();
    expect(screen.queryByText("Chưa có lựa chọn nào")).not.toBeInTheDocument();
  });
});
