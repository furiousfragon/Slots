import SwiftUI

struct ContentView: View {
    @State var slot = [
        "apple", "cherry", "star" 
    ]
    @State var slot1 = Array(repeating: Array(repeating: "", count: 10), count: 3) // Store image names
    @State var offsets = Array(repeating: Array(repeating: CGFloat(0), count: 10), count: 3) // Track vertical offsets
    @State var coins = 1000

    var body: some View {
        ZStack {
            Color(.yellow)
                .opacity(0.8)
            Image("Image")
                .resizable()
                .frame(height:500)
                .foregroundColor(.yellow)
            ScrollView(.horizontal) {
                HStack(spacing: 35) {
                    ForEach(0..<3, id: \.self) { i in
                        VStack(spacing: 10) {
                            ForEach(0..<10, id: \.self) { j in
                                Image(slot1[i][j]) // Use the image name to create the Image
                                    .resizable()
                                    .frame(width: 100, height: 100)
                                    .offset(y: offsets[i][j]) // Apply vertical offset
                                    .animation(.easeInOut(duration: 0.3), value: offsets[i][j]) // Animate changes
                            }
                        }
                    }
                }
                .padding()
            }
            VStack {
                ZStack{
                    Rectangle()
                        .foregroundColor(.yellow)
                        .frame(height: 300)
                        .ignoresSafeArea(edges: .top)
                    Image("jackpot")
                        .resizable()
                        .foregroundColor(.yellow)
                        .frame(width: .infinity, height:300)
                        .ignoresSafeArea(edges: .top)
                        .opacity(0.8)
                }
                HStack{
                    Rectangle()
                        .stroke(Color.black, lineWidth: 20)
                        .frame(width: .infinity/3, height: 200)
                        .ignoresSafeArea(edges: .top)
                    Rectangle()
                        .stroke(Color.black, lineWidth: 20)
                        .frame(width: .infinity/3, height: 200)
                        .ignoresSafeArea(edges: .top)
                    Rectangle()
                        .stroke(Color.black, lineWidth: 20)
                        .frame(width: .infinity/3, height: 200)
                        .ignoresSafeArea(edges: .top)
                }
                ZStack{
                    Rectangle()
                        .foregroundColor(.yellow)
                        .frame(height: 400)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .ignoresSafeArea(edges: .top)
            VStack{
                Spacer()
                Spacer()
                Button(action: {
                    Task {
                        // Deduct coins for each spin
                        coins -= 10
                        await multipleMove()
                    }
                }) {
                    Text("SPIN")
                        .padding(30)
                        .font(.system(size: 24, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .foregroundColor(.yellow)
                        .cornerRadius(10)
                }
                .padding()
                Text("Coins: \(coins)")
                    .padding(10)
                    .background(Color.white)
                    .foregroundColor(.yellow)
                    .cornerRadius(10)
                Spacer()
            }
        }
        .onAppear {
            populateSlots()
        }
    }

    func populateSlots() {
        for i in 0..<3 {
            for j in 0..<10 {
                slot1[i][j] = slot[Int.random(in: 0..<slot.count)]
            }
        }
    }

    func moveImagesDownSmoothly(i: Int) {
        for j in stride(from: 9, through: 1, by: -1) {
            offsets[i][j] = offsets[i][j - 1]
        }
        offsets[i][0] = -120
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            for j in (1..<10).reversed() {
                offsets[i][j] = 0
                slot1[i][j] = slot1[i][j - 1]
            }
            offsets[i][0] = 0
            slot1[i][0] = slot[Int.random(in: 0..<slot.count)]
        }
    }

    func multipleMove() async {
        let numberOfMoves = Int.random(in: 50..<75)
        await moveOneFull(nom:numberOfMoves,i:0)
        await moveOneFull(nom:numberOfMoves,i:1)
        await moveOneFull(nom:numberOfMoves,i:2)
        try? await Task.sleep(nanoseconds: 5_000_000) // 0.5 seconds
                
                // Now that all asynchronous moves have completed, check for win.
                checkForWin()
    }

    func moveOneFull(nom: Int, i: Int) async {
        for x in 0..<nom {
            moveImagesDownSmoothly(i:i)
            await performAsyncTask(change: 5^x)
        }
    }

    func performAsyncTask(change: Int) async {
        try? await Task.sleep(nanoseconds: UInt64(100+change*100))
    }

    func checkForWin(){
        
        // If the images on the payline (fourth row, i.e. index 3) match
        if slot1[0][4] == slot1[1][4] && slot1[1][4] == slot1[2][4] {
            coins += 100 // Award coins for a win
        }
    }
}

#Preview {
    ContentView()
}
