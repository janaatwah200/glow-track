import SwiftUI

struct ContentView: View {
    var body: some View {
        HStack(spacing: 16) {
            // City Image from URL
            AsyncImage(url: URL(string: "https://cdn.britannica.com/70/2570-050-9B4D2A29/Skyline-Riyadh-Saudi-Arabia.jpg")) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                ProgressView() // loading spinner while image loads
            }
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            // Text VStack
            VStack(alignment: .leading, spacing: 4) {
                Text("Riyadh")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("Capital of Saudi Arabia")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Right-side icon
            Image(systemName: "flag.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundColor(.green)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

#Preview {
    ContentView()
}
