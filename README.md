# Desktop Agenda

A to-do widget for [Übersicht](https://tracesof.net/uebersicht/) on macOS. Keep tasks, priorities, and due dates visible on your desktop.

[Download the ZIP](https://raw.githubusercontent.com/MaiwulanjiangMaiming/Desktop-Widget/refs/heads/main/Desktop%20Agenda.widget.zip) · [View in the Übersicht gallery](https://tracesof.net/uebersicht-widgets/#Desktop-Widget)

![Desktop Agenda showing a task list with priorities, a due date, a subtask, and completed work](https://raw.githubusercontent.com/MaiwulanjiangMaiming/Desktop-Widget/refs/heads/main/screenshot.png)

## Install

1. Install and open [Übersicht](https://tracesof.net/uebersicht/).
2. Download and unzip `Desktop Agenda.widget.zip`.
3. Choose **Open Widgets Folder** from the Übersicht menu bar icon and move `Desktop Agenda.widget` into that folder.

## Manage tasks

- Use **+** in the header to add a category, or **+** beside a category to add a task.
- Click a task to edit its text, priority, due date, or category. Hover over a task to add a subtask.
- Click the checkbox to finish or reopen a task. Completed tasks are grouped under **Done**.
- Choose **Undo** after removing a task or category, or clearing completed tasks. The button stays available for up to 10 seconds.

## Edit the task file

Your list lives in `~/Documents/todo.yaml`. Use the document button to open it in your editor. Agenda checks for changes automatically, and the refresh button reloads it on demand.

```text
# Work
- Review the launch checklist
  priority: high
  due: 2027-01-15
  - Check the mobile layout
- [x] Draft release notes
```

Start a category with `#`, indent subtasks and metadata with two spaces, and use `- [x]` for completed tasks. Priorities are `high`, `medium`, and `low`. Due dates use `YYYY-MM-DD`.

## Optional AI commands

Open **AI Settings** with the gear button and enter the full OpenAI-compatible `/chat/completions` URL, a model name, and an API key if your provider requires one. Type a command such as “Add a task to review the draft this Friday.” Enter sends it, and Shift+Enter starts a new line.

The configured provider receives the command and your current task list.
