//
//  ContentView.swift
//  ListView
//
//  Created by 高橋知憲 on 2025/11/02.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        FirstView() // FirstViewを表示
        //SecondView()
    }
}



// リストを表示するビュー
struct FirstView: View {
    
    // "TasksData"というキーでUserDefaultsに保存されたものを監視
    @AppStorage("TasksData") private var tasksData = Data()
    
    // タスクを入れておくための配列
    @State var tasksArray: [Task] = []
    
    // 画面生成時にtasksDataをデコードした値をtasksArrayに入れる
    init() {
        if let decodedTasks = try? JSONDecoder().decode([Task].self, from: tasksData) {
            _tasksArray = State(initialValue: decodedTasks)
            print(tasksArray)
        }
    }
    
    
    var body: some View {
        NavigationStack { // 画面の管理等に使用する
            
            //"Add New Task"をタップするとSecondViewへ遷移するようにリンク設定
            NavigationLink {
                SecondView(tasksArray: $tasksArray)
                    .navigationTitle(Text("Add Task"))
            } label: {
                Text("Add New Task")
                    .font(.system(size: 20, weight: .bold))
                    .padding()
            }

            List {
                // tasksArrayの中身をリストに表示
                ForEach(tasksArray) { task in
                    Text(task.taskItem)
                }
                .onMove { from, to in
                    replaceRow(from, to)
                }
            }
            // ナビゲーションバーに編集ボタンを追加
            .toolbar(content: {
                EditButton()
            })
            .navigationTitle("Task List") //ナビゲーションのタイトル
        }
        .padding()
    }
    // 配列の並び替え処理と並び替え後の保存
    func replaceRow(_ from: IndexSet, _ to: Int ){
        tasksArray.move(fromOffsets: from, toOffset: to) //配列内での並び替え
        if let encodedArray = try? JSONEncoder().encode(tasksArray) {
            tasksData = encodedArray // エンコードできたらAppStorageに渡す(保存・更新)
        }
    }
}



// タスク追加画面の構造体
struct SecondView: View {
    // 1つ前の画面に戻るための変数dismissを定義
    @Environment(\.dismiss) private var dismiss
    
    // テキストフィールドに入力された文字を格納する変数
    @State private var task: String = ""
    
    // Taskの配列
    @Binding var tasksArray: [Task]
    
    var body: some View {
        // タスクを入力するフィールド
        TextField("Enter your task", text: $task)
            .textFieldStyle(.roundedBorder)
            .padding()
        
        // タスク追加ボタン
        Button {
            // ボタンを押したときの処理
            addTask(newTask: task) //入力されたタスクの追加・保存
            task = ""         // テキストフィールドの初期化
            print(tasksArray) // tasksArrayの中身をコンソールに出力
            
        } label: {
            Text("Add")
        }
        .buttonStyle(.borderedProminent)
        .tint(.orange)
        .padding()
        Spacer() // スペースを埋める
    }
    
    // タスク追加(保存)の関数
    func addTask(newTask: String) {
        //テキストフィールドが空白ではないときだけ処理
        if !newTask.isEmpty {
            let task = Task(taskItem: newTask) // Taskインスタンス化
            var array = tasksArray  // 一時的な配列arrayにtasksArrayを渡す
            array.append(task) // taskを配列arrayに追加
            
            // エンコードがうまくいったらUserDefaultsに保存
            if let encodedData = try? JSONEncoder().encode(array) {
                UserDefaults.standard.setValue(encodedData, forKey: "TasksData") //保存処理
                tasksArray = array // 最新のTaskの配列をtasksArrayに反映
                dismiss() // 前の画面に戻る
            }
        }
    }
}

//
//#Preview("SecondView") {
//    SecondView()
//}

#Preview("FirstView") {
    FirstView()
}

#Preview {
    ContentView()
}
