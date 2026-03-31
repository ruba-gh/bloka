//
//  ContentView.swift
//  bloka
//
//  Created by Ruba Alghamdi on 12/10/1447 AH.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            HStack{
                Button("shop"){
                    
                }
                Spacer()
                Button("sound"){
                    
                }
            }
            VStack{
                ZStack{
                    Rectangle()
                        .frame(width: 200, height: 100)
                        .foregroundColor(.purple)
                    HStack{
                        Text("Normal")
                        Image(systemName: "crown.fill")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        
                    }
                }
                ZStack{
                    Rectangle()
                        .frame(width: 200, height: 100)
                        .foregroundColor(.purple)
                    HStack{
                        Text("Twist")
                        Image(systemName: "crown.fill")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        
                    }
                }
                ZStack{
                    Rectangle()
                        .frame(width: 200, height: 100)
                        .foregroundColor(.purple)
                    HStack{
                        Text("Gems")
                        Image(systemName: "crown.fill")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        
                    }
                }
            }
            
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
