import SwiftUI

struct SizeGuideView: View {

    @Environment(\.dismiss) private var dismiss

    private let rows: [(size: String, chest: String, length: String, shoulder: String)] = [
        ("S", "52", "66", "47"),
        ("M", "55", "68", "49"),
        ("L", "58", "70", "51"),
        ("XL", "61", "72", "53"),
        ("2XL", "64", "74", "55"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                BrandHeader(text: "SIZE GUIDE", size: 13, tracking: 4)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(Theme.cream)
                }
            }
            .padding(.top, 28)
            .padding(.bottom, 28)

            grid

            Text("Garment measurements in centimetres, taken flat. FAMRIXY pieces are cut boxy — size down for a closer fit.")
                .font(.system(size: 11, weight: .light))
                .lineSpacing(5)
                .foregroundStyle(Theme.creamDim)
                .padding(.top, 24)

            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    private var grid: some View {
        VStack(spacing: 0) {
            headerRow
            Hairline()
            ForEach(rows, id: \.size) { row in
                dataRow(row)
                Hairline()
            }
        }
    }

    private var headerRow: some View {
        HStack {
            cell("SIZE", dim: true)
            cell("CHEST", dim: true)
            cell("LENGTH", dim: true)
            cell("SHOULDER", dim: true)
        }
        .padding(.vertical, 12)
    }

    private func dataRow(_ row: (size: String, chest: String, length: String, shoulder: String)) -> some View {
        HStack {
            cell(row.size)
            cell(row.chest)
            cell(row.length)
            cell(row.shoulder)
        }
        .padding(.vertical, 14)
    }

    private func cell(_ text: String, dim: Bool = false) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .light))
            .tracking(1.5)
            .foregroundStyle(dim ? Theme.creamDim : Theme.cream)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
