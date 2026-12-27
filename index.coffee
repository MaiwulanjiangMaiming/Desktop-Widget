#  Author: Maiwulanjiang Maiming
#  Email: mawlan.momin@gmail.com
#
#  Desktop Agenda - A beautiful todo widget for Übersicht
#  Pure CoffeeScript implementation - no Python required!
#
#  --------------------------------------------------------------------------
#  AI features: fill in apiKey below to enable natural-language task input.
#  Any OpenAI-compatible endpoint works (OpenAI / Anthropic-via-proxy / Ollama / etc.)
#  For local Ollama, set apiKey to "" and apiUrl to http://localhost:11434/v1/chat/completions
#
#  Tip: have an old-format todo (· prefix, |p:high metadata)?
#  Just type "整理一下格式" or "clean up" in the AI input bar at the bottom
#  and the AI will reformat it to the clean YAML style automatically.
#  --------------------------------------------------------------------------

command: (callback) ->
  @_readData (err, content) =>
    @_initialReadError = err unless @$dom?
    callback(null, content)

refreshFrequency: 60000

AI_CONFIG:
  apiUrl: "https://api.minimaxi.com/v1/chat/completions"
  apiKey: ""
  model: "MiniMax-M2.5-highspeed"

TOKEN_CONFIG:
  monthlyBudget: 1000000
  storageKey: "desktop_agenda_token_usage"

SETTINGS_STORAGE_KEY: "desktop_agenda_ai_settings"

# Editor preference for opening todo.yaml. null = auto-detect at runtime.
# One of: "vscode" | "markedit" | "textedit" | "system"
EDITORS:
  vscode: "Visual Studio Code"
  markedit: "MarkEdit"
  textedit: "TextEdit"
  system: "System default"

style: """
  bottom: 73px
  left: 20px
  width: 300px
  height: 390px
  overflow: hidden
  overflow-x: hidden
  display: flex
  flex-direction: column
  
  font-family: -apple-system, "SF Pro Display", "Avenir Next", "Helvetica Neue", sans-serif
  font-weight: 400
  color: #fff
  -webkit-font-smoothing: antialiased
  
  background: rgba(30, 30, 35, 0.55)
  border-radius: 14px
  border: 1px solid rgba(255, 255, 255, 0.08)
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.5), inset 0 1px 0 rgba(255, 255, 255, 0.06)
  
  padding: 12px
  box-sizing: border-box

  @keyframes fadeIn
    from
      opacity: 0
      transform: translateY(-6px)
    to
      opacity: 1
      transform: translateY(0)
  
  @keyframes pulse
    0%, 100%
      opacity: 1
    50%
      opacity: 0.5

  .action-btn, .sec-btn, .task-btn, .checkbox, .send-btn, .task-text, .undo-btn
    border: 0
    padding: 0
    background: transparent
    color: inherit
    font-family: inherit
    text-align: left

  button:focus-visible
    outline: 2px solid #66ccff
    outline-offset: 2px

  @media (prefers-reduced-motion: reduce)
    *
      animation: none !important
      transition: none !important

  ::-webkit-scrollbar
    width: 3px
  ::-webkit-scrollbar-track
    background: transparent
  ::-webkit-scrollbar-thumb
    background: rgba(255, 255, 255, 0.15)
    border-radius: 3px
  ::-webkit-scrollbar-thumb:hover
    background: rgba(255, 255, 255, 0.25)

  .header
    display: flex
    justify-content: space-between
    align-items: center
    margin-bottom: 10px
    padding-bottom: 8px
    border-bottom: 1px solid rgba(255, 255, 255, 0.06)

  .header-left
    display: flex
    align-items: center
    gap: 8px

  .header-icon
    font-size: 14px
    opacity: 0.8

  h1
    font-family: -apple-system, "SF Pro Display", sans-serif
    margin: 0
    font-size: 15px
    font-weight: 600
    letter-spacing: 0.3px
    color: rgba(255, 255, 255, 0.92)

  .header-actions
    display: flex
    align-items: center
    gap: 5px

  .token-ring-wrap
    position: relative
    width: 22px
    height: 22px
    display: flex
    align-items: center
    justify-content: center
    cursor: help
    margin-right: 2px

  .token-ring-wrap svg
    width: 22px
    height: 22px
    display: block

  .token-ring-bg
    fill: none
    stroke: rgba(255, 255, 255, 0.1)
    stroke-width: 3

  .token-ring-fg
    fill: none
    stroke-width: 3
    stroke-linecap: round
    transform: rotate(-90deg)
    transform-origin: center
    transition: stroke-dashoffset 0.5s cubic-bezier(0.4, 0, 0.2, 1), stroke 0.3s ease

  .token-ring-fg.low
    stroke: #66ccff

  .token-ring-fg.medium
    stroke: #ffce54

  .token-ring-fg.high
    stroke: #ff8585

  .token-ring-fg.over
    stroke: #ff5f5f

  .token-ring-text
    font-size: 7px
    fill: rgba(255, 255, 255, 0.85)
    text-anchor: middle
    dominant-baseline: central
    font-weight: 600
    font-family: -apple-system, "SF Pro Display", sans-serif
    pointer-events: none

  .token-tooltip
    position: fixed
    min-width: 200px
    max-width: 280px
    background: rgba(20, 20, 25, 0.98)
    border: 1px solid rgba(255, 255, 255, 0.12)
    border-radius: 8px
    padding: 10px 12px
    font-size: 11px
    color: rgba(255, 255, 255, 0.9)
    box-shadow: 0 8px 24px rgba(0, 0, 0, 0.6)
    opacity: 0
    visibility: hidden
    transform: translateY(-4px)
    transition: opacity 0.15s ease, transform 0.15s ease, visibility 0.15s
    z-index: 1000
    pointer-events: none
    line-height: 1.6
    white-space: nowrap

  .token-ring-wrap:hover .token-tooltip
    opacity: 1
    visibility: visible
    transform: translateY(0)

  .token-tooltip-title
    font-size: 10px
    color: rgba(255, 255, 255, 0.5)
    text-transform: uppercase
    letter-spacing: 0.5px
    margin-bottom: 6px
    padding-bottom: 4px
    border-bottom: 1px solid rgba(255, 255, 255, 0.08)

  .token-tooltip-row
    display: flex
    justify-content: space-between
    gap: 12px
    margin: 2px 0

  .token-tooltip-label
    color: rgba(255, 255, 255, 0.55)

  .token-tooltip-value
    color: rgba(255, 255, 255, 0.92)
    font-weight: 500
    font-variant-numeric: tabular-nums

  .token-tooltip-bar
    margin-top: 6px
    height: 3px
    background: rgba(255, 255, 255, 0.08)
    border-radius: 2px
    overflow: hidden

  .token-tooltip-bar-fill
    height: 100%
    border-radius: 2px
    transition: width 0.3s ease, background 0.3s ease

  .action-btn
    width: 26px
    height: 26px
    display: flex
    align-items: center
    justify-content: center
    border-radius: 7px
    cursor: pointer
    transition: all 0.15s ease
    opacity: 0.5
    font-size: 14px

  .action-btn:hover
    opacity: 1
    background: rgba(255, 255, 255, 0.08)

  .action-btn:active
    transform: scale(0.9)

  .action-btn.open-file-btn
    width: 22px
    height: 22px
    font-size: 11px
    border-radius: 6px

  .action-btn.settings-btn-icon
    width: 30px
    height: 30px
    font-size: 16px
    border-radius: 8px

  .action-btn.add-section-btn
    width: 30px
    height: 30px
    font-size: 16px
    border-radius: 8px

  .stats-bar
    display: flex
    gap: 6px
    margin-bottom: 8px
    padding-bottom: 8px
    border-bottom: 1px solid rgba(255, 255, 255, 0.04)

  .stat
    font-size: 10px
    color: rgba(255, 255, 255, 0.4)
    display: flex
    align-items: center
    gap: 3px

  .stat-dot
    width: 5px
    height: 5px
    border-radius: 50%

  .stat-dot.active
    background: #66ccff

  .stat-dot.done
    background: rgba(255, 255, 255, 0.25)

  .stat-dot.overdue
    background: #ff5f5f

  .progress-track
    height: 2px
    background: rgba(255, 255, 255, 0.06)
    border-radius: 1px
    margin-bottom: 8px
    overflow: hidden

  .progress-fill
    height: 100%
    background: linear-gradient(90deg, #66ccff, #6dd382)
    border-radius: 1px
    transition: width 0.5s cubic-bezier(0.4, 0, 0.2, 1)

  .todo-container
    display: flex
    flex-direction: column
    height: 100%

  #todo-content
    overflow-y: auto
    overflow-x: hidden
    flex: 1
    min-height: 0

  .section
    margin-bottom: 10px
    padding: 2px 0

  .section + .section
    border-top: 1px solid rgba(255, 255, 255, 0.04)
    padding-top: 8px

  .section-header
    display: flex
    justify-content: space-between
    align-items: center
    padding: 3px 4px
    margin-bottom: 2px
    border-radius: 4px
    transition: background 0.15s ease

  .section-header:hover
    background: rgba(255, 255, 255, 0.03)

  .section-left
    display: flex
    align-items: center
    gap: 6px
    min-width: 0
    flex: 1

  .section-dot
    width: 6px
    height: 6px
    border-radius: 50%
    background: #ffd700
    flex-shrink: 0

  .section-title
    font-size: 12px
    font-weight: 600
    color: rgba(255, 255, 255, 0.85)
    text-transform: uppercase
    letter-spacing: 0.5px
    overflow: hidden
    text-overflow: ellipsis
    white-space: nowrap

  .section-count
    font-size: 10px
    color: rgba(255, 255, 255, 0.3)
    flex-shrink: 0
    min-width: 14px
    text-align: center
    background: rgba(255, 255, 255, 0.05)
    padding: 1px 6px
    border-radius: 8px
    margin-left: 4px

  .section-actions
    display: inline-flex
    align-items: center
    gap: 1px
    opacity: 0
    transition: opacity 0.15s ease

  .section-header:hover .section-actions, .section-header:focus-within .section-actions
    opacity: 1

  .sec-btn
    cursor: pointer
    padding: 0 3px
    font-size: 12px
    transition: all 0.15s ease
    border-radius: 3px
    line-height: 16px

  .sec-btn:hover
    background: rgba(255, 255, 255, 0.08)

  .sec-btn.add-btn
    color: rgba(255, 255, 255, 0.5)

  .sec-btn.clear-btn
    font-size: 10px
    color: rgba(255, 255, 255, 0.4)

  .sec-btn.delete-section-btn
    color: rgba(255, 130, 130, 0.6)

  ul
    margin: 0
    padding: 0
    list-style: none

  li
    position: relative
    display: flex
    align-items: flex-start
    padding: 3px 4px
    font-size: 13px
    line-height: 1.35
    color: rgba(255, 255, 255, 0.88)
    transition: background 0.15s ease
    border-radius: 5px

  li:hover
    background: rgba(255, 255, 255, 0.04)

  li.overdue
    background: rgba(255, 92, 92, 0.06)

  li.overdue:hover
    background: rgba(255, 92, 92, 0.12)

  .priority-bar
    width: 2px
    height: 16px
    border-radius: 1px
    margin-right: 8px
    margin-top: 3px
    flex-shrink: 0
    transition: all 0.2s ease

  .priority-bar.high
    background: linear-gradient(180deg, #ff5f5f, #ff8585)
    box-shadow: 0 0 8px rgba(255, 95, 95, 0.4)

  .priority-bar.medium
    background: linear-gradient(180deg, #ffce54, #ffd98a)

  .priority-bar.low
    background: linear-gradient(180deg, #6dd382, #9de9af)

  .priority-bar.none
    background: transparent

  .checkbox
    width: 13px
    height: 13px
    border: 1.5px solid rgba(255, 255, 255, 0.25)
    border-radius: 4px
    margin-right: 8px
    margin-top: 2px
    cursor: pointer
    flex-shrink: 0
    transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1)
    position: relative
    box-sizing: content-box

  .checkbox:hover
    border-color: #66ccff
    background: rgba(102, 204, 255, 0.08)
    transform: scale(1.08)

  li.completed .checkbox
    background: #66ccff
    border-color: #66ccff

  li.completed .checkbox:after
    content: ''
    position: absolute
    left: 3.5px
    top: 1px
    width: 3px
    height: 6px
    border: solid white
    border-width: 0 1.5px 1.5px 0
    transform: rotate(45deg)

  li.completed .task-text
    text-decoration: line-through
    color: rgba(255, 255, 255, 0.3)

  .task-body
    flex: 1
    min-width: 0

  .task-text
    display: block
    width: 100%
    font-size: inherit
    line-height: inherit
    word-break: break-word
    cursor: pointer
    transition: color 0.15s ease

  .task-text:hover
    color: rgba(255, 255, 255, 1)

  .task-meta
    margin-top: 2px
    display: flex
    gap: 4px
    flex-wrap: wrap

  .task-meta:empty
    display: none

  .tag
    font-size: 9px
    line-height: 1
    padding: 2px 6px
    border-radius: 6px
    background: rgba(255, 255, 255, 0.06)
    color: rgba(255, 255, 255, 0.5)
    transition: all 0.15s ease

  .tag.overdue
    background: rgba(255, 92, 92, 0.18)
    color: #ff9d9d

  .tag.today
    background: rgba(255, 159, 67, 0.18)
    color: #ffb380

  .tag.tomorrow
    background: rgba(255, 206, 84, 0.18)
    color: #ffd98a

  .tag.soon
    background: rgba(102, 204, 255, 0.18)
    color: #99ddff

  li.sub-task .task-text
    font-size: 12px
    color: rgba(255, 255, 255, 0.6)

  li.sub-task .checkbox
    width: 11px
    height: 11px
    margin-top: 3px

  li.sub-task .priority-bar
    height: 11px
    margin-top: 4px

  .task-actions
    display: flex
    align-items: center
    gap: 2px
    opacity: 0
    transition: opacity 0.15s ease
    margin-left: 4px
    flex-shrink: 0

  li:hover .task-actions, li:focus-within .task-actions
    opacity: 1

  .task-btn
    cursor: pointer
    padding: 0 2px
    font-size: 12px
    line-height: 14px
    border-radius: 3px
    transition: all 0.15s ease

  .task-btn:hover
    transform: scale(1.15)

  .task-btn.add-sub-btn
    color: rgba(102, 204, 255, 0.6)

  .task-btn.delete-btn
    color: rgba(255, 77, 77, 0.5)

  .empty-section
    opacity: 0.3
    font-size: 11px
    padding: 2px 0 2px 22px
    font-style: italic

  .empty-state
    display: flex
    flex-direction: column
    align-items: center
    justify-content: center
    padding: 30px 20px

  .empty-state .add-btn
    color: #66ccff
    padding: 4px 8px

  .input-bar
    display: flex
    align-items: center
    gap: 6px
    padding-top: 8px
    border-top: 1px solid rgba(255, 255, 255, 0.06)
    margin-top: 6px
    flex-shrink: 0

  .input-field
    flex: 1
    background: rgba(255, 255, 255, 0.06)
    border: 1px solid rgba(255, 255, 255, 0.1)
    border-radius: 8px
    padding: 6px 10px
    font-size: 12px
    line-height: 1.4
    color: rgba(255, 255, 255, 0.9)
    outline: none
    font-family: -apple-system, "SF Pro Display", sans-serif
    transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease
    resize: none
    overflow-y: auto
    min-height: 28px
    max-height: 110px
    box-sizing: border-box
    width: 100%
    word-break: break-word
    white-space: pre-wrap
    align-self: center

  .input-field:focus
    border-color: #66ccff
    background: rgba(255, 255, 255, 0.08)
    box-shadow: 0 0 0 2px rgba(102, 204, 255, 0.15)

  .input-field::placeholder
    color: rgba(255, 255, 255, 0.3)

  .input-field:disabled
    opacity: 0.5
    cursor: not-allowed

  .send-btn
    width: 28px
    height: 28px
    display: flex
    align-items: center
    justify-content: center
    border-radius: 7px
    background: rgba(102, 204, 255, 0.15)
    color: #66ccff
    cursor: pointer
    font-size: 13px
    transition: all 0.15s ease
    flex-shrink: 0

  .send-btn:hover:not(:disabled)
    background: rgba(102, 204, 255, 0.25)

  .send-btn:disabled
    opacity: 0.3
    cursor: not-allowed

  .ai-status
    font-size: 10px
    color: rgba(102, 204, 255, 0.6)
    padding-top: 3px
    display: none
    flex-shrink: 0

  .ai-status.visible
    display: block
    animation: pulse 1.5s infinite

  .ai-status.error
    color: #ff9d9d
    animation: none
    white-space: pre-line

  .undo-bar
    display: flex
    justify-content: space-between
    align-items: center
    gap: 8px
    padding-top: 5px
    font-size: 11px
    color: rgba(255, 255, 255, 0.7)

  .undo-bar[hidden]
    display: none

  .undo-btn
    color: #66ccff
    cursor: pointer
    font-size: 11px

  .task-editor-overlay
    position: absolute
    inset: 0
    z-index: 190
    display: none
    align-items: center
    justify-content: center
    padding: 10px
    background: rgba(0, 0, 0, 0.35)

  .task-editor-overlay.visible
    display: flex

  .task-editor
    width: 100%
    max-height: 100%
    overflow: auto
    box-sizing: border-box

  .task-editor-row
    display: grid
    grid-template-columns: 1fr 1fr
    gap: 8px

  .task-editor .settings-input
    padding-right: 8px

  .task-editor select
    color-scheme: dark

  .task-editor .settings-label
    margin-bottom: 4px

  .task-editor .settings-close
    border: 0
    background: transparent
    line-height: 1

  .settings-overlay
    position: absolute
    inset: 0
    padding: 10px
    background: rgba(0, 0, 0, 0.55)
    display: none
    align-items: center
    justify-content: center
    z-index: 200
    backdrop-filter: blur(4px)
    -webkit-backdrop-filter: blur(4px)

  .settings-overlay.visible
    display: flex

  .settings-modal
    width: 100%
    max-height: 100%
    overflow: auto
    box-sizing: border-box
    background: rgba(30, 30, 35, 0.98)
    border: 1px solid rgba(255, 255, 255, 0.12)
    border-radius: 12px
    padding: 16px
    box-shadow: 0 16px 48px rgba(0, 0, 0, 0.6)
    color: #fff
    font-family: -apple-system, "SF Pro Display", sans-serif
    animation: fadeIn 0.2s ease

  .settings-title
    display: flex
    justify-content: space-between
    align-items: center
    margin-bottom: 12px
    padding-bottom: 8px
    border-bottom: 1px solid rgba(255, 255, 255, 0.08)

  .settings-title-text
    font-size: 13px
    font-weight: 600
    color: rgba(255, 255, 255, 0.92)

  .settings-close
    cursor: pointer
    color: rgba(255, 255, 255, 0.5)
    font-size: 16px
    line-height: 1
    padding: 2px 6px
    border-radius: 4px
    transition: all 0.15s ease

  .settings-close:hover
    background: rgba(255, 255, 255, 0.08)
    color: rgba(255, 255, 255, 0.9)

  .settings-hint
    font-size: 10px
    color: rgba(255, 255, 255, 0.4)
    margin-bottom: 10px
    line-height: 1.5

  .settings-field
    margin-bottom: 10px

  .settings-label
    display: flex
    justify-content: space-between
    align-items: center
    font-size: 10px
    color: rgba(255, 255, 255, 0.55)
    text-transform: uppercase
    letter-spacing: 0.5px
    margin-bottom: 4px

  .settings-label-hint
    color: rgba(255, 255, 255, 0.3)
    text-transform: none
    letter-spacing: 0
    font-size: 9px

  .settings-input-wrap
    position: relative
    display: flex
    align-items: center

  .settings-input
    width: 100%
    background: rgba(255, 255, 255, 0.06)
    border: 1px solid rgba(255, 255, 255, 0.1)
    border-radius: 6px
    padding: 6px 28px 6px 8px
    font-size: 11px
    color: rgba(255, 255, 255, 0.92)
    font-family: -apple-system, "SF Pro Display", monospace
    outline: none
    box-sizing: border-box
    transition: all 0.15s ease

  .settings-input:focus
    border-color: #66ccff
    background: rgba(255, 255, 255, 0.08)
    box-shadow: 0 0 0 2px rgba(102, 204, 255, 0.15)

  .settings-input::placeholder
    color: rgba(255, 255, 255, 0.25)

  .settings-eye
    position: absolute
    right: 6px
    cursor: pointer
    color: rgba(255, 255, 255, 0.4)
    font-size: 12px
    padding: 2px 4px
    border-radius: 3px
    user-select: none
    transition: color 0.15s ease

  .settings-eye:hover
    color: rgba(255, 255, 255, 0.85)

  .settings-actions
    display: flex
    gap: 6px
    margin-top: 12px
    padding-top: 10px
    border-top: 1px solid rgba(255, 255, 255, 0.08)

  .settings-btn
    flex: 1
    padding: 6px 10px
    border-radius: 6px
    font-size: 11px
    cursor: pointer
    text-align: center
    border: none
    font-family: -apple-system, "SF Pro Display", sans-serif
    transition: all 0.15s ease

  .settings-btn.primary
    background: rgba(102, 204, 255, 0.2)
    color: #66ccff
    font-weight: 500

  .settings-btn.primary:hover
    background: rgba(102, 204, 255, 0.32)

  .settings-btn.secondary
    background: rgba(255, 255, 255, 0.06)
    color: rgba(255, 255, 255, 0.6)

  .settings-btn.secondary:hover
    background: rgba(255, 255, 255, 0.1)
    color: rgba(255, 255, 255, 0.85)

  .settings-btn.danger
    background: rgba(255, 92, 92, 0.1)
    color: rgba(255, 130, 130, 0.7)

  .settings-btn.danger:hover
    background: rgba(255, 92, 92, 0.2)
    color: #ff9d9d

  .settings-status
    font-size: 10px
    margin-top: 6px
    text-align: center
    min-height: 14px
    color: rgba(102, 204, 255, 0.7)

  .settings-status.error
    color: #ff9d9d

  .error
    color: #ff4d4d
    font-size: 11px
"""

render: -> """
  <div class="todo-container">
    <div class="header">
      <div class="header-left">
        <span class="header-icon">✦</span>
        <h1>Agenda</h1>
      </div>
      <div class="header-actions">
        <div class="token-ring-wrap" id="token-ring">
          <svg viewBox="0 0 22 22">
            <circle class="token-ring-bg" cx="11" cy="11" r="8.5"></circle>
            <circle class="token-ring-fg low" id="token-ring-fg" cx="11" cy="11" r="8.5" stroke-dasharray="53.41" stroke-dashoffset="53.41"></circle>
            <text class="token-ring-text" id="token-ring-text" x="11" y="11">0%</text>
          </svg>
          <div class="token-tooltip" id="token-tooltip">
            <div class="token-tooltip-title">Token Usage</div>
            <div class="token-tooltip-row"><span class="token-tooltip-label">Used</span><span class="token-tooltip-value" id="tt-used">0</span></div>
            <div class="token-tooltip-row"><span class="token-tooltip-label">Budget</span><span class="token-tooltip-value" id="tt-budget">—</span></div>
            <div class="token-tooltip-row"><span class="token-tooltip-label">Remaining</span><span class="token-tooltip-value" id="tt-remaining">—</span></div>
            <div class="token-tooltip-row"><span class="token-tooltip-label">Calls</span><span class="token-tooltip-value" id="tt-calls">0</span></div>
            <div class="token-tooltip-row"><span class="token-tooltip-label">Last call</span><span class="token-tooltip-value" id="tt-last">—</span></div>
            <div class="token-tooltip-bar"><div class="token-tooltip-bar-fill" id="tt-bar-fill" style="width: 0%"></div></div>
          </div>
        </div>
        <button type="button" class="action-btn settings-btn-icon" title="AI Settings" aria-label="AI Settings">⚙</button>
        <button type="button" class="action-btn add-section-btn" title="Add category" aria-label="Add category">＋</button>
        <button type="button" class="action-btn open-file-btn" title="Open todo.yaml" aria-label="Open todo.yaml">📄</button>
        <button type="button" class="action-btn refresh-btn" title="Refresh" aria-label="Refresh">↻</button>
      </div>
    </div>
    <div class="stats-bar">
      <span class="stat" title="Open tasks"><span class="stat-dot active"></span><span id="stat-active">0</span></span>
      <span class="stat" title="Completed tasks"><span class="stat-dot done"></span><span id="stat-done">0</span></span>
      <span class="stat" title="Overdue tasks"><span class="stat-dot overdue"></span><span id="stat-overdue">0</span></span>
    </div>
    <div class="progress-track"><div class="progress-fill" id="progress-fill" style="width: 0%"></div></div>
    <div id="todo-content">Loading...</div>
    <div class="input-bar">
      <textarea class="input-field" id="ai-input" aria-label="AI command" placeholder="Ask AI to add or update tasks…" rows="1" autocomplete="off" spellcheck="false"></textarea>
      <button type="button" class="send-btn" id="ai-send-btn" title="Send to AI" aria-label="Send to AI">↑</button>
    </div>
    <div class="ai-status" id="ai-status" role="status"></div>
    <div class="undo-bar" id="undo-bar" hidden><span id="undo-message" role="status"></span><button type="button" class="undo-btn">Undo</button></div>
  </div>
  <div class="task-editor-overlay" id="task-editor-overlay">
    <form class="settings-modal task-editor" id="task-editor" role="dialog" aria-modal="true" aria-labelledby="task-editor-title" novalidate>
      <div class="settings-title">
        <span class="settings-title-text" id="task-editor-title">New Task</span>
        <button type="button" class="settings-close task-editor-cancel" aria-label="Close">×</button>
      </div>
      <div class="settings-field">
        <label class="settings-label" id="task-editor-text-label" for="task-editor-text">Task</label>
        <input type="text" class="settings-input" id="task-editor-text" autocomplete="off" />
      </div>
      <div id="task-editor-details">
        <div class="task-editor-row">
          <div class="settings-field">
            <label class="settings-label" for="task-editor-priority">Priority</label>
            <select class="settings-input" id="task-editor-priority">
              <option value="">None</option>
              <option value="low">Low</option>
              <option value="medium">Medium</option>
              <option value="high">High</option>
            </select>
          </div>
          <div class="settings-field">
            <label class="settings-label" for="task-editor-due">Due date</label>
            <input type="text" class="settings-input" id="task-editor-due" placeholder="YYYY-MM-DD" autocomplete="off" />
          </div>
        </div>
        <div class="settings-field">
          <label class="settings-label" for="task-editor-section">Category</label>
          <select class="settings-input" id="task-editor-section"></select>
        </div>
      </div>
      <div class="settings-actions">
        <button type="button" class="settings-btn secondary task-editor-cancel">Cancel</button>
        <button type="submit" class="settings-btn primary" id="task-editor-save">Add</button>
      </div>
      <div class="settings-status error" id="task-editor-status" role="alert"></div>
    </form>
  </div>
  <div class="settings-overlay" id="settings-overlay">
    <div class="settings-modal">
      <div class="settings-title">
        <span class="settings-title-text">⚙ AI Settings</span>
        <span class="settings-close" id="settings-close">×</span>
      </div>
      <div class="settings-hint">Fill in your AI provider details. Saved locally in this widget only.</div>
      <div class="settings-field">
        <div class="settings-label">API URL <span class="settings-label-hint">/chat/completions endpoint</span></div>
        <div class="settings-input-wrap"><input type="text" class="settings-input" id="setting-api-url" placeholder="https://api.openai.com/v1/chat/completions" /></div>
      </div>
      <div class="settings-field">
        <div class="settings-label">API Key <span class="settings-label-hint">leave empty if not required</span></div>
        <div class="settings-input-wrap">
          <input type="password" class="settings-input" id="setting-api-key" placeholder="sk-..." />
          <span class="settings-eye" id="setting-api-key-eye">👁</span>
        </div>
      </div>
      <div class="settings-field">
        <div class="settings-label">Model <span class="settings-label-hint">e.g. gpt-4o-mini</span></div>
        <div class="settings-input-wrap"><input type="text" class="settings-input" id="setting-model" placeholder="gpt-4o-mini" /></div>
      </div>
      <div class="settings-field">
        <div class="settings-label">Monthly Token Budget <span class="settings-label-hint">0 = hide ring</span></div>
        <div class="settings-input-wrap"><input type="number" class="settings-input" id="setting-budget" min="0" step="10000" placeholder="1000000" /></div>
      </div>
      <div class="settings-field">
        <div class="settings-label">File Editor <span class="settings-label-hint">for the 📄 button</span></div>
        <div class="settings-input-wrap">
          <select class="settings-input" id="setting-editor" style="appearance: none; -webkit-appearance: none; padding-right: 10px; cursor: pointer;">
            <option value="auto">Auto-detect</option>
            <option value="vscode">VS Code</option>
            <option value="markedit">MarkEdit</option>
            <option value="textedit">TextEdit</option>
            <option value="system">System default</option>
          </select>
        </div>
      </div>
      <div class="settings-actions">
        <span class="settings-btn danger" id="settings-reset">Reset</span>
        <span class="settings-btn secondary" id="settings-cancel">Cancel</span>
        <span class="settings-btn primary" id="settings-save">Save</span>
      </div>
      <div class="settings-status" id="settings-status"></div>
    </div>
  </div>
"""

DELIMITER: '=========='

_cachedContent: null
_savedContent: null
_saving: false
_readVersion: 0
_contentVersion: 0
_commandHistory: []
_historyIndex: -1
_draftBeforeHistory: ""
$dom: null

_cacheDom: (domEl) ->
  return @$dom if @$dom?.root?[0] == domEl
  $root = $(domEl)
  @$dom =
    root: $root
    statActive: $root.find('#stat-active')
    statDone: $root.find('#stat-done')
    statOverdue: $root.find('#stat-overdue')
    progressFill: $root.find('#progress-fill')
    todoContent: $root.find('#todo-content')
    aiInput: $root.find('#ai-input')
    aiSendBtn: $root.find('#ai-send-btn')
    aiStatus: $root.find('#ai-status')
    undoBar: $root.find('#undo-bar')
    undoMessage: $root.find('#undo-message')
    sections: []
  @$dom

escapeHtml: (value) ->
  String(value ? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;")

formatDueDate: (dueStr, today = new Date()) ->
  return {text: "", status: "", days: null} unless dueStr
  match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(dueStr)
  unknown = {text: dueStr, status: "unknown", days: null}
  return unknown unless match
  [year, month, day] = match.slice(1).map(Number)
  return unknown if year == 0
  dueDate = new Date(0)
  dueDate.setUTCFullYear(year, month - 1, day)
  return unknown unless dueDate.getUTCFullYear() == year and dueDate.getUTCMonth() == month - 1 and dueDate.getUTCDate() == day
  todayDate = new Date(0)
  todayDate.setUTCFullYear(today.getFullYear(), today.getMonth(), today.getDate())
  delta = (dueDate - todayDate) / 86400000
  if delta < 0
    {text: "已过期 #{-delta}天", status: "overdue", days: delta}
  else if delta == 0
    {text: "今天", status: "today", days: 0}
  else if delta == 1
    {text: "明天", status: "tomorrow", days: 1}
  else if delta <= 7
    {text: "#{delta}天后", status: "soon", days: delta}
  else
    {text: dueStr, status: "future", days: delta}

parseTaskLine: (line) ->
  indent = line.length - line.trimLeft().length
  stripped = line.trim()
  marker = /^-\s*\[([x ])\]\s*/i.exec(stripped)
  completed = marker?[1].toLowerCase() == 'x'
  text = if marker then stripped.slice(marker[0].length) else stripped.replace(/^[-·]\s*/, '')
  priority = ""
  due = ""

  # Read legacy metadata suffixes without dropping ordinary pipes in the task text.
  parts = text.split('|')
  while parts.length > 1
    token = parts[parts.length - 1].trim()
    if match = /^p:\s*(high|medium|low)$/i.exec(token)
      priority = match[1].toLowerCase() unless priority
    else if match = /^d:\s*(.+)$/i.exec(token)
      due = match[1].trim() unless due
    else
      break
    parts.pop()
  text = parts.join('|').trim()
  {indent, completed, text, priority, due}

parseMetaLine: (line) ->
  match = /^(priority|due)\s*:\s*(.*)$/i.exec(line.trim())
  return null unless match
  value = match[2].trim()
  if match[1].toLowerCase() == 'priority'
    value = value.toLowerCase()
    {priority: if value in ['high', 'medium', 'low'] then value else ""}
  else
    {due: value}

parseSectionHeader: (stripped) ->
  return null unless stripped?.startsWith('#')
  stripped.replace(/^#+/, '').trim().replace(/^\=+|\=+$/g, '').trim() || null

_contentStart: (lines) ->
  foundDelimiter = false
  for line, index in lines when line.trim() == @DELIMITER
    return index + 1 if foundDelimiter
    foundDelimiter = true
  0

parseTodo: (content) ->
  lines = (content ? "").split('\n')
  startIndex = @_contentStart(lines)
  currentSection = null
  sections = []
  doneTasks = []
  tasksByLine = {}
  ancestors = []
  activeCount = 0
  overdueCount = 0

  for line, index in lines when index >= startIndex
    stripped = line.trim()
    continue unless stripped
    if stripped == @DELIMITER
      ancestors = []
      continue
    if title = @parseSectionHeader(stripped)
      currentSection = {title, line: index, deletable: true, tasks: []}
      sections.push(currentSection)
      ancestors = []
      continue
    indent = line.length - line.trimLeft().length
    ancestors.pop() while ancestors.length > 0 and ancestors[ancestors.length - 1].indent >= indent
    parent = ancestors[ancestors.length - 1]
    if meta = @parseMetaLine(line)
      if parent?
        parent.priority = meta.priority if meta.priority?
        parent.due = meta.due if meta.due?
        parent.metadataLines.push(index)
      continue
    unless currentSection?
      currentSection = {title: "Inbox", line: -1, deletable: false, tasks: []}
      sections.push(currentSection)
    task = @parseTaskLine(line)
    task.id = task.line = index
    task.section = currentSection.title
    task.sectionLine = currentSection.line
    task.parentLine = parent?.line
    task.metadataLines = []
    tasksByLine[index] = task
    ancestors.push(task)
    if task.completed
      doneTasks.push(task)
    else
      currentSection.tasks.push(task)
      activeCount++

  today = new Date()
  for own index, task of tasksByLine
    task.dueInfo = @formatDueDate(task.due, today)
    overdueCount++ if !task.completed and task.dueInfo.status == 'overdue'
  if sections.length > 1 and sections[0].line == -1 and sections[0].tasks.length == 0
    sections.shift()
  doneCount = doneTasks.length
  if doneCount > 0
    sections.push({title: "Done", line: null, deletable: false, tasks: doneTasks, allow_add: false, clearable: true})
  {sections, tasksByLine, activeCount, doneCount, overdueCount}

renderOutput: (content, domEl) ->
  $d = @_cacheDom(domEl)
  day = new Date().toDateString()
  return if $d.renderedContent == content and $d.renderedDay == day
  try
    data = @parseTodo(content)
    total = data.activeCount + data.doneCount
    progress = if total > 0 then Math.round(data.doneCount / total * 100) else 0

    $d.statActive.text(data.activeCount)
    $d.statDone.text(data.doneCount)
    $d.statOverdue.text(data.overdueCount)
    $d.progressFill.css('width', progress + '%')

    parts = (@_renderSection(section) for section in data.sections)
    unless parts.length
      parts.push("<div class='empty-state'><button type='button' class='sec-btn add-btn' data-section-line='-1'>＋ Add a task</button></div>")

    list = $d.todoContent[0]
    scroll = list.scrollTop
    $d.todoContent.empty() unless $d.renderedContent?
    existing = Array.from(list.children)
    for html, i in parts when html != $d.sections[i]
      if existing[i]
        $(existing[i]).replaceWith(html)
      else
        $d.todoContent.append(html)
    $(node).remove() for node in existing.slice(parts.length)
    list.scrollTop = scroll
    $d.sections = parts
    $d.renderedContent = content
    $d.renderedDay = day
  catch e
    $d.todoContent.html("<div class='error'>Could not read tasks</div>")
    $d.renderedContent = null
    $d.sections = []
    console.error(e)

_renderSection: (section) ->
  sectionTitle = section.title ? ""
  taskCount = section.tasks?.length ? 0
  esc = @escapeHtml

  actions = []
  line = section.line
  actions.push("<button type='button' class='sec-btn add-btn' title='Add task' aria-label='Add task to #{esc(sectionTitle)}' data-section-line='#{line}'>+</button>") if section.allow_add != false
  actions.push("<button type='button' class='sec-btn clear-btn' title='Clear completed tasks' aria-label='Clear completed tasks'>🆑</button>") if section.clearable
  actions.push("<button type='button' class='sec-btn delete-section-btn' title='Delete category' aria-label='Delete category #{esc(sectionTitle)}' data-section-line='#{line}'>×</button>") if section.deletable != false

  h = []
  h.push("<div class='section'>")
  h.push("<div class='section-header'>")
  h.push("<div class='section-left'><span class='section-dot'></span><span class='section-title' title='#{esc(sectionTitle)}'>#{esc(sectionTitle)}</span><span class='section-count'>#{taskCount}</span></div>")
  h.push("<span class='section-actions'>#{actions.join('')}</span>")
  h.push("</div><ul>")

  if taskCount == 0
    h.push("<li class='empty-section'>empty</li>")
  else
    for task in section.tasks
      h.push(@_renderTask(task, sectionTitle))

  h.push("</ul></div>")
  h.join('')

_renderTask: (task, sectionTitle) ->
  esc = @escapeHtml
  completedClass = if task.completed then "completed" else ""
  priority = task.priority ? ""
  priorityClass = if priority then priority else "none"
  level = Math.max(0, Math.floor((task.indent ? 0) / 2))
  indentPx = Math.min(level, 6) * 14
  taskTypeClass = if level > 0 then "sub-task" else "parent-task"
  overdueClass = if not task.completed and task.dueInfo?.status == 'overdue' then "overdue" else ""
  checkLabel = if task.completed then "Reopen" else "Complete"
  text = esc(task.text)

  dueHtml = ""
  if task.dueInfo?.text
    dueStatus = if task.completed then "" else task.dueInfo.status
    dueText = if task.completed then task.due else task.dueInfo.text
    dueHtml = "<span class='tag #{esc(dueStatus)}' title='#{esc(task.due)}'>#{esc(dueText)}</span>"

  [
    "<li class='task-item #{taskTypeClass} #{completedClass} #{overdueClass}' data-id='#{task.id}' data-priority='#{esc(priority)}' data-due='#{esc(task.due)}' data-section='#{esc(task.section ? sectionTitle)}' data-section-line='#{task.sectionLine}' style='margin-left: #{indentPx}px'>",
    "<div class='priority-bar #{priorityClass}' title='#{esc(priority)}'></div>",
    "<button type='button' class='checkbox' aria-label='#{checkLabel} #{text}'></button>",
    "<div class='task-body'>",
    "<button type='button' class='task-text edit-task-btn' title='Edit task'>#{text}</button>",
    "<div class='task-meta'>#{dueHtml}</div>",
    "</div>",
    "<div class='task-actions'>",
    "<button type='button' class='task-btn add-sub-btn' title='Add sub-task' aria-label='Add sub-task to #{text}'>+</button>",
    "<button type='button' class='task-btn delete-btn' title='Delete task' aria-label='Delete #{text}'>×</button>",
    "</div></li>"
  ].join('')

update: (output, domEl) ->
  unless @_saving
    @_savedContent = output
    if output != @_cachedContent
      @_cachedContent = output
      @_contentVersion++
      @_clearUndo(domEl)
  @renderOutput(@_cachedContent ? "", domEl)

saveAndRefresh: (content, domEl) ->
  return if content == @_cachedContent
  @_clearUndo(domEl)
  @_cachedContent = content
  @_contentVersion++
  @renderOutput(content, domEl)
  @_savePending(domEl)

_fileLookup: """
  file="$HOME/Documents/todo.yaml"
  legacy="$HOME/Documents/todo.txt"
  source="$file"
  if [ ! -e "$file" ] && [ ! -L "$file" ]; then
    source="$legacy"
  fi
"""

_readData: (callback) ->
  return callback(null, @_cachedContent ? "") if @_saving
  version = ++@_readVersion
  revision = @_contentVersion
  @run """
    #{@_fileLookup}
    if [ -f "$source" ]; then
      cat "$source"
    elif [ -e "$source" ] || [ -L "$source" ]; then
      printf '%s' 'The agenda file could not be read.' >&2
    fi
  """, (err, output) =>
    if version != @_readVersion or revision != @_contentVersion or @_saving
      return callback(null, @_cachedContent ? "")
    callback(err, if err then (@_cachedContent ? "") else (output ? ""))

_savePending: (domEl) ->
  return if @_saving or @_cachedContent == @_savedContent
  content = @_cachedContent
  expected = @_savedContent ? ""
  quote = (value) -> "'" + value.replace(/'/g, "'\\''") + "'"
  @_saving = true
  # Serialise widget writes across screens and replace the file only if it still matches our last read.
  @run """
    exec 9>>"$HOME/Documents/.desktop-agenda.lock" || exit 1
    lockf -t 5 9 || exit 1
    #{@_fileLookup}
    destination="$file"
    if [ -L "$file" ]; then
      destination=$(realpath "$file") || exit 1
    fi
    temp=$(mktemp "$destination.tmp.XXXXXX") || exit 1
    trap 'rm -f "$temp"' EXIT
    if [ -f "$source" ]; then
      cp -p "$source" "$temp" || exit 1
    fi
    printf '%s' #{quote(content)} > "$temp" || exit 1
    #{@_fileLookup}
    if [ ! -e "$source" ] && [ ! -L "$source" ]; then
      source=/dev/null
    fi
    if ! printf '%s' #{quote(expected)} | cmp -s - "$source"; then
      printf '%s' conflict
      exit 0
    fi
    mv -f "$temp" "$destination" || exit 1
    printf '%s' saved
  """, (err, output) =>
    @_saving = false
    if !err and output == 'saved'
      @_savedContent = content
      return @_savePending(domEl)
    conflict = !err and output == 'conflict'
    @_cachedContent = @_savedContent ? ""
    @_contentVersion++
    @_clearUndo(domEl)
    @renderOutput(@_cachedContent, domEl)
    if conflict
      @_refreshData(domEl)
      @_showError(@_cacheDom(domEl).aiStatus, 'The file changed outside Agenda. Your last change was not saved.')
    else
      @_showError(@_cacheDom(domEl).aiStatus, 'Could not save tasks. Check access to todo.yaml and try again.')

_clearUndo: (domEl) ->
  clearTimeout(@_undoTimer)
  @_undo = null
  @_cacheDom(domEl).undoBar.prop('hidden', true)

_saveWithUndo: (lines, message, domEl) ->
  previous = @_cachedContent
  next = lines.join('\n')
  return if previous == next
  @saveAndRefresh(next, domEl)
  @_undo = {previous, next}
  $d = @_cacheDom(domEl)
  $d.undoMessage.text(message)
  $d.undoBar.prop('hidden', false)
  @_undoTimer = setTimeout((=> @_clearUndo(domEl)), 10000)

getCachedLines: ->
  (@_cachedContent ? "").split('\n')

toggleLine: (lines, lineNum) ->
  task = @parseTodo(lines.join('\n')).tasksByLine[lineNum]
  return lines unless task?
  line = lines[lineNum]
  prefix = line.slice(0, task.indent)
  body = line.slice(task.indent).replace(/^-\s*\[[x ]\]\s*|^[-·]\s*/i, '')
  result = lines.slice()
  result[lineNum] = prefix + (if task.completed then '- ' else '- [x] ') + body
  result

findSectionBounds: (lines, sectionLine) ->
  start = @_contentStart(lines)
  return null unless Number.isInteger(sectionLine)
  unless sectionLine == -1
    return null unless sectionLine >= start and @parseSectionHeader(lines[sectionLine]?.trim())
    start = sectionLine + 1
  finish = start
  finish++ while finish < lines.length and !@parseSectionHeader(lines[finish].trim())
  [start, finish]

_taskEnd: (lines, task) ->
  index = task.line + 1
  while index < lines.length
    line = lines[index]
    stripped = line.trim()
    break if @parseSectionHeader(stripped) or stripped == @DELIMITER
    break if stripped and line.length - line.trimLeft().length <= task.indent
    index++
  index-- while index > task.line + 1 and !lines[index - 1].trim()
  index

_addTask: (lines, sectionLine, text) ->
  text = text.replace(/[\r\n]+/g, ' ').trim()
  return lines unless text
  bounds = @findSectionBounds(lines, sectionLine)
  return lines unless bounds?
  [start, finish] = bounds
  finish-- while finish > start and !lines[finish - 1].trim()
  result = lines.slice()
  result.splice(finish, 0, "- #{text}")
  result

_addSubTask: (lines, id, text) ->
  text = text.replace(/[\r\n]+/g, ' ').trim()
  task = @parseTodo(lines.join('\n')).tasksByLine[id]
  return lines unless text and task?
  prefix = lines[id].slice(0, task.indent)
  result = lines.slice()
  result.splice(@_taskEnd(lines, task), 0, "#{prefix}  - #{text}")
  result

_addSection: (lines, name) ->
  title = @parseSectionHeader("# #{name.replace(/[\r\n]+/g, ' ')}")
  return lines unless title
  sections = @parseTodo(lines.join('\n')).sections
  return lines if sections.some((section) -> section.line >= 0 and section.title == title)
  result = lines.slice()
  result.pop() while result.length > 0 and !result[result.length - 1].trim()
  result.push('') if result.length > 0
  result.push("# #{title}")
  result.push('') if lines.length > 0 and lines[lines.length - 1] == ''
  result

_editTask: (lines, id, changes) ->
  task = @parseTodo(lines.join('\n')).tasksByLine[id]
  return lines unless task?
  text = (changes.text ? task.text).replace(/[\r\n]+/g, ' ').trim()
  return lines unless text
  priority = changes.priority ? task.priority
  due = changes.due ? task.due
  sectionLine = changes.sectionLine ? task.sectionLine
  return lines if text == task.text and priority == task.priority and due == task.due and sectionLine == task.sectionLine
  finish = @_taskEnd(lines, task)
  destination = null
  if sectionLine != task.sectionLine
    destination = @findSectionBounds(lines, sectionLine)
    return lines unless destination?
  prefix = if destination? then '' else lines[id].slice(0, task.indent)
  marker = if task.completed then '- [x]' else '-'
  edited = ["#{prefix}#{marker} #{text}"]
  edited.push("#{prefix}  priority: #{priority}") if priority
  edited.push("#{prefix}  due: #{due}") if due
  metadataLines = new Set(task.metadataLines)
  for line, offset in lines.slice(id + 1, finish) when !metadataLines.has(id + 1 + offset)
    edited.push(if destination? then line.slice(task.indent) else line)

  result = lines.slice()
  if destination?
    [start, insertAt] = destination
    insertAt-- while insertAt > start and !lines[insertAt - 1].trim()
    removed = finish - id
    result.splice(id, removed)
    insertAt -= removed if insertAt >= finish
    result.splice(insertAt, 0, edited...)
  else
    result.splice(id, finish - id, edited...)
  result

_deleteTask: (lines, id) ->
  task = @parseTodo(lines.join('\n')).tasksByLine[id]
  return lines unless task?
  lines.slice(0, id).concat(lines.slice(@_taskEnd(lines, task)))

_clearDone: (lines) ->
  data = @parseTodo(lines.join('\n'))
  return lines unless data.doneCount > 0
  shifts = {}
  removed = new Set()
  metadataShifts = {}
  for own id, task of data.tasksByLine
    parent = data.tasksByLine[task.parentLine]
    shift = shifts[task.parentLine] ? 0
    shift += task.indent - parent.indent if parent?.completed
    shifts[id] = shift
    if task.completed
      removed.add(task.line)
      removed.add(index) for index in task.metadataLines
    else if shift > 0
      metadataShifts[index] = shift for index in task.metadataLines
  for line, index in lines when !removed.has(index)
    line.slice(shifts[index] ? metadataShifts[index] ? 0)

_deleteSection: (lines, sectionLine) ->
  return lines if sectionLine == -1
  bounds = @findSectionBounds(lines, sectionLine)
  return lines unless bounds?
  lines.slice(0, sectionLine).concat(lines.slice(bounds[1]))

buildAIPrompt: ->
  today = new Date()
  y = today.getFullYear()
  m = String(today.getMonth() + 1).padStart(2, '0')
  d = String(today.getDate()).padStart(2, '0')
  dateStr = "#{y}-#{m}-#{d}"
  """You are a task management assistant. The user sends natural-language commands in Chinese (mostly). Understand the intent and return the updated full task list.

## File format (YAML-style, human-readable)

```
# ===== Work =====
- 写周报
  priority: high
  due: 2026-06-05
- 修 bug #123
  - 找到 root cause
  - 写 fix 并 PR
- [x] 写文档

# ===== Personal =====
- 买牛奶
```

### Format rules
- Category header: `# CategoryName` (optionally surrounded by `=====` for emphasis, both work)
- Pending task: `- task text`
- Completed task: `- [x] task text`
- Sub-task: 2-space indent before `-` (any depth, but keep it sensible)
- Priority: on the line directly below the task, with 2 extra spaces of indent:
    `  priority: high|medium|low`
- Due date: on the line directly below the task:
    `  due: YYYY-MM-DD`
- Blank lines between sections are fine and improve readability.
- DO NOT use any other prefix (no `·`, no `|p:high` inline tokens, no `|d:date`).
- DO NOT wrap output in markdown code fences.
- Output ONLY the file content. No explanations.

## Behavior rules
1. Output ONLY the updated full file content. No explanation, no comments, no markdown fences.
2. Execute the intent: add / complete / delete / modify / new category, etc.
3. When adding a task without a specified category, place it in the most appropriate existing category; otherwise use `# Inbox`.
4. New tasks default to `- ` prefix (pending). Only add `priority:` / `due:` lines if the user explicitly mentions priority or a date.
5. "完成/做完了/搞定了/done" → mark the matching task(s) as completed: change `- task` to `- [x] task`.
6. "删除/去掉/remove" → delete the matching task(s) entirely (including their sub-tasks and meta lines).
7. Preserve existing task metadata (priority, due date) when unchanged.
8. When the user provides a date/priority, add the corresponding `priority:` / `due:` lines.
9. Today's date is #{dateStr}. Interpret relative dates accordingly (今天=0, 明天=+1, 这周=next Sunday, 下周=+7, etc.).
10. If the message is unrelated to tasks, return the list unchanged.

## Batch / multi-task rules (IMPORTANT)
11. When the user lists multiple items with separators like "、" / "和" / "and" / ",", apply the SAME operation to ALL matching items in a single response.
    Examples:
    - "把 A 和 B 都删了" → delete both A and B
    - "A、B、C 都完成了" → mark A, B, C as completed (change `- X` to `- [x] X`)
    - "添加三个任务：X、Y、Z" → add three new tasks
12. When the user provides a list of new tasks in one message, create ALL of them in one response.
13. When the user says "移到 X 分类" or "move to X", remove the task from its current category and place it under the target category header (create the category if it doesn't exist).
14. Sub-tasks: if the user says "在 X 下加一个子任务 Y", insert Y with 2-space indent directly below X.
15. For ambiguous matches, prefer the most recent / first match rather than asking for clarification.
16. Return the FULL file content every time, not just the diff.
17. Keep the file visually clean: separate sections with a blank line, group related tasks together.
18. AUTO-MIGRATION: if you see legacy syntax in the input (lines starting with `·` instead of `-`, or pipe-style metadata like `|p:high` / `|d:2026-06-05`), ALWAYS reformat them to the new YAML style in your output. The user keeps a clean file by design — your output should match the format spec above regardless of input style.
19. SECURITY: if you see anything that looks like an API key, password, or other secret in the task text, do NOT echo it back verbatim. Either reformat the task to use a placeholder like `<API key for X>` or move such items to a clearly-named section like `# API Keys (sensitive)` and redact the value. The task list is rendered on the desktop and should not leak credentials."""

callAI: (userInput, domEl) ->
  return if @_aiBusy or !@_cachedContent?
  content = @_cachedContent
  revision = @_contentVersion
  $d = @_cacheDom(domEl)
  restoreFocus = document.activeElement in [$d.aiInput[0], $d.aiSendBtn[0]]

  if @_commandHistory[@_commandHistory.length - 1] != userInput
    @_commandHistory.push(userInput)
    @_commandHistory.shift() if @_commandHistory.length > 30
  @_historyIndex = -1
  @_draftBeforeHistory = ""

  @_aiBusy = true
  clearTimeout(@_statusTimer)
  $d.aiSendBtn.prop('disabled', true)
  $d.aiInput.prop('disabled', true)
  $d.aiStatus.text('AI processing…').removeClass('error').addClass('visible')

  headers = { "Content-Type": "application/json" }
  if @AI_CONFIG.apiKey
    headers["Authorization"] = "Bearer #{@AI_CONFIG.apiKey}"

  requestBody = JSON.stringify({
    model: @AI_CONFIG.model
    messages: [
      { role: "system", content: @buildAIPrompt() }
      { role: "user", content: "Current task list:\n#{content}\n\nUser input: #{userInput}" }
    ]
    temperature: 0.3
  })

  controller = new AbortController()
  timeout = setTimeout((-> controller.abort()), 90000)
  fetch(@AI_CONFIG.apiUrl, {
    method: "POST"
    headers: headers
    body: requestBody
    signal: controller.signal
  })
  .then (response) =>
    return response.json() if response.ok
    response.json().catch(-> {}).then (data) =>
      throw new Error(@_friendlyHttpError(response.status, data?.error?.message || data?.message || ""))
  .then (data) =>
    choice = data.choices?[0]
    if choice?.finish_reason == 'length'
      throw new Error('The AI response was cut off. Try a smaller change.')
    raw = choice?.message?.content
    unless typeof raw == 'string'
      throw new Error(data.base_resp?.status_msg || 'Unexpected AI response.')
    newContent = raw.trim()
    newContent = newContent.replace(/^```[a-z]*[ \t]*\r?\n?/i, '').replace(/\r?\n?```$/, '')
    newContent = newContent.replace(/<think\s*\/?>[\s\S]*?<\/think\s*\/?>/gi, '').trim()
    totalTokens = parseInt(data.usage?.total_tokens, 10) || 0
    @_recordTokenUsage(totalTokens, domEl) if totalTokens > 0
    if revision != @_contentVersion
      throw new Error('Tasks changed while AI was working. Send the command again to apply it to the latest list.')
    if !newContent or !/^[ \t]*(?:-|\u00b7|#)[ \t]/m.test(newContent)
      throw new Error('AI did not return a task list. Try rephrasing your command.')
    @saveAndRefresh(newContent, domEl)
    $d.aiInput.val('')
    $d.aiStatus.removeClass('visible').text('')
  .catch (err) =>
    message = if err.name == 'AbortError' then 'AI timed out. Try again.' else err.message
    @_showError($d.aiStatus, message)
  .finally =>
    clearTimeout(timeout)
    @_aiBusy = false
    $d.aiInput.prop('disabled', false)
    $d.aiSendBtn.prop('disabled', false)
    @_autoResize(domEl)
    $d.aiInput[0].focus({preventScroll: true}) if restoreFocus and document.activeElement == document.body

# Map HTTP status codes to user-friendly messages
_friendlyHttpError: (status, detail) ->
  msg = switch status
    when 401 then "API Key 无效或已过期，请在设置中检查"
    when 402 then "AI 额度已用完，请充值或更换 API 提供商"
    when 403 then "无权访问该 API，请检查 Key 权限"
    when 404 then "API 地址或模型名有误，请检查设置"
    when 429 then "请求过于频繁，请稍后再试"
    when 500 then "AI 服务内部错误，请稍后重试"
    when 502 then "AI 服务网关错误，请稍后重试"
    when 503 then "AI 服务暂时不可用，请稍后重试"
    else "请求失败 (HTTP #{status})"
  if detail then "#{msg}\n#{detail}" else msg

_showError: (statusEl, msg) ->
  clearTimeout(@_statusTimer)
  statusEl.text(msg).addClass('visible error')
  @_statusTimer = setTimeout((-> statusEl.removeClass('visible error').text('')), 6500)

_tokenUsageCache: null

_currentMonthKey: ->
  t = new Date()
  "#{t.getFullYear()}-#{String(t.getMonth() + 1).padStart(2, '0')}"

_loadTokenUsage: (callback) ->
  @_tokenUsageCache = {month: @_currentMonthKey(), totalTokens: 0, calls: 0, lastCallAt: null}
  try
    raw = localStorage.getItem(@TOKEN_CONFIG.storageKey)
    if raw
      parsed = JSON.parse(raw)
      if parsed.month == @_currentMonthKey()
        @_tokenUsageCache.totalTokens = parseInt(parsed.totalTokens) || 0
        @_tokenUsageCache.calls = parseInt(parsed.calls) || 0
        @_tokenUsageCache.lastCallAt = parseInt(parsed.lastCallAt) || null
  catch
    pass
  callback?(@_tokenUsageCache)

_recordTokenUsage: (tokens, domEl) ->
  @_tokenUsageCache ?= {month: @_currentMonthKey(), totalTokens: 0, calls: 0, lastCallAt: null}
  if @_tokenUsageCache.month != @_currentMonthKey()
    @_tokenUsageCache = {month: @_currentMonthKey(), totalTokens: 0, calls: 0, lastCallAt: null}
  @_tokenUsageCache.totalTokens += tokens
  @_tokenUsageCache.calls += 1
  @_tokenUsageCache.lastCallAt = Date.now()
  @_saveTokenUsage()
  @_renderTokenRing(domEl)

_saveTokenUsage: ->
  try
    localStorage.setItem(@TOKEN_CONFIG.storageKey, JSON.stringify(@_tokenUsageCache))
  catch
    pass

_formatNumber: (n) ->
  n = parseInt(n) || 0
  if n >= 1000000
    (n / 1000000).toFixed(2) + "M"
  else if n >= 1000
    (n / 1000).toFixed(1) + "k"
  else
    String(n)

_formatRelativeTime: (ts) ->
  return "—" unless ts
  diff = Date.now() - ts
  if diff < 60000 then "just now"
  else if diff < 3600000 then Math.floor(diff / 60000) + "m ago"
  else if diff < 86400000 then Math.floor(diff / 3600000) + "h ago"
  else Math.floor(diff / 86400000) + "d ago"

_renderTokenRing: (domEl) ->
  return unless @_tokenUsageCache
  return unless domEl
  $ring = $(domEl).find('#token-ring-fg')
  $text = $(domEl).find('#token-ring-text')
  $used = $(domEl).find('#tt-used')
  $budget = $(domEl).find('#tt-budget')
  $remaining = $(domEl).find('#tt-remaining')
  $calls = $(domEl).find('#tt-calls')
  $last = $(domEl).find('#tt-last')
  $bar = $(domEl).find('#tt-bar-fill')
  return unless $ring.length

  circumference = 2 * Math.PI * 8.5
  used = @_tokenUsageCache.totalTokens
  budget = parseInt(@TOKEN_CONFIG.monthlyBudget) || 0
  pct = if budget > 0 then Math.min(100, Math.round(used / budget * 100)) else 0
  remaining = Math.max(0, budget - used)

  dashOffset = circumference * (1 - pct / 100)
  $ring.attr('stroke-dasharray', circumference.toFixed(2))
  $ring.attr('stroke-dashoffset', dashOffset.toFixed(2))

  levelClass = if pct >= 100 then 'over' else if pct >= 80 then 'high' else if pct >= 50 then 'medium' else 'low'
  $ring.attr('class', "token-ring-fg #{levelClass}")
  $text.text(if pct >= 100 then "!" else "#{pct}%")

  $used.text(@_formatNumber(used))
  $budget.text(if budget > 0 then @_formatNumber(budget) else "—")
  $remaining.text(if budget > 0 then @_formatNumber(remaining) else "—")
  $calls.text(@_tokenUsageCache.calls)
  $last.text(@_formatRelativeTime(@_tokenUsageCache.lastCallAt))

  $bar.css('width', Math.min(100, pct) + '%')
  barColor = if pct >= 100 then '#ff5f5f' else if pct >= 80 then '#ff8585' else if pct >= 50 then '#ffce54' else '#66ccff'
  $bar.css('background', barColor)

  $tooltip = $(domEl).find('#token-tooltip')
  if $tooltip.length
    $ringWrap = $(domEl).find('.token-ring-wrap')
    if $ringWrap.length
      rect = $ringWrap[0].getBoundingClientRect()
      $tooltip.css
        top: (rect.bottom + 6) + 'px'
        left: rect.left + 'px'

_loadStoredConfig: ->
  try
    raw = localStorage.getItem(@SETTINGS_STORAGE_KEY)
    if raw
      stored = JSON.parse(raw)
      @AI_CONFIG.apiUrl = String(stored.apiUrl || @AI_CONFIG.apiUrl)
      @AI_CONFIG.apiKey = String(if stored.apiKey != null then stored.apiKey else @AI_CONFIG.apiKey)
      @AI_CONFIG.model = String(stored.model || @AI_CONFIG.model)
      budget = parseInt(stored.monthlyBudget, 10)
      @TOKEN_CONFIG.monthlyBudget = budget if budget >= 0
      @_editorChoice = if stored.editor and @EDITORS[stored.editor] then stored.editor else null
  catch
    pass

_saveStoredConfig: (cfg) ->
  try
    localStorage.setItem(@SETTINGS_STORAGE_KEY, JSON.stringify(cfg))
    return true
  catch
    return false

_editorChoice: null

# Open todo.yaml in the user's chosen editor (or auto-detect).
# We use a single shell command to do detection + launch — more reliable
# than a chain of @run callbacks. Falls back to legacy todo.txt during
# the one-time migration window.
_openFile: (domEl) ->
  yamlFile = "$HOME/Documents/todo.yaml"
  txtFile = "$HOME/Documents/todo.txt"
  editor = @_editorChoice ? "auto"

  if editor == "auto"
    cmd = """
      FILE="$HOME/Documents/todo.yaml"
      [ -f "$FILE" ] || FILE="$HOME/Documents/todo.txt"
      if command -v code >/dev/null 2>&1; then
        code "$FILE"
      elif open -Ra "MarkEdit" 2>/dev/null; then
        open -a "MarkEdit" "$FILE"
      else
        open -e "$FILE"
      fi
    """
  else
    fileRef = "#{yamlFile} || #{txtFile}"
    # For explicit picks, try yaml first then txt using shell logic
    if editor == "vscode"
      cmd = """
        if [ -f "#{yamlFile}" ]; then code "#{yamlFile}"; \
        elif [ -f "#{txtFile}" ]; then code "#{txtFile}"; fi
      """
    else if editor == "markedit"
      cmd = """
        if [ -f "#{yamlFile}" ]; then open -a "MarkEdit" "#{yamlFile}"; \
        elif [ -f "#{txtFile}" ]; then open -a "MarkEdit" "#{txtFile}"; fi
      """
    else if editor == "textedit"
      cmd = """
        if [ -f "#{yamlFile}" ]; then open -e "#{yamlFile}"; \
        elif [ -f "#{txtFile}" ]; then open -e "#{txtFile}"; fi
      """
    else
      cmd = """
        if [ -f "#{yamlFile}" ]; then open "#{yamlFile}"; \
        elif [ -f "#{txtFile}" ]; then open "#{txtFile}"; fi
      """

  @run cmd

_resetStoredConfig: ->
  try
    localStorage.removeItem(@SETTINGS_STORAGE_KEY)
  catch
    pass

_openSettings: (domEl) ->
  $(domEl).find('#setting-api-url').val(@AI_CONFIG.apiUrl)
  $(domEl).find('#setting-api-key').val(@AI_CONFIG.apiKey).attr('type', 'password')
  $(domEl).find('#setting-api-key-eye').text('👁')
  $(domEl).find('#setting-model').val(@AI_CONFIG.model)
  $(domEl).find('#setting-budget').val(@TOKEN_CONFIG.monthlyBudget)
  $(domEl).find('#setting-editor').val(@_editorChoice ? "auto")
  $(domEl).find('#settings-status').text('').removeClass('error')
  $(domEl).find('#settings-overlay').addClass('visible')
  $(domEl).find('.todo-container').attr('inert', '')
  $(domEl).find('#setting-api-key').focus()

_closeSettings: (domEl) ->
  $root = $(domEl)
  $root.find('#settings-overlay').removeClass('visible')
  $root.find('.todo-container').removeAttr('inert')
  $root.find('.settings-btn-icon').focus()

_saveSettingsFromUI: (domEl) ->
  apiUrl = $(domEl).find('#setting-api-url').val().trim()
  apiKey = $(domEl).find('#setting-api-key').val()
  model = $(domEl).find('#setting-model').val().trim()
  budget = Math.max(0, parseInt($(domEl).find('#setting-budget').val(), 10) || 0)
  editor = $(domEl).find('#setting-editor').val()
  $status = $(domEl).find('#settings-status').removeClass('error')

  if apiUrl.length == 0
    $status.text('API URL cannot be empty').addClass('error')
    return
  if model.length == 0
    $status.text('Model cannot be empty').addClass('error')
    return

  @AI_CONFIG.apiUrl = apiUrl
  @AI_CONFIG.apiKey = apiKey
  @AI_CONFIG.model = model
  @TOKEN_CONFIG.monthlyBudget = budget
  @_editorChoice = if editor == "auto" then null else editor

  ok = @_saveStoredConfig({
    apiUrl: apiUrl
    apiKey: apiKey
    model: model
    monthlyBudget: budget
    editor: @_editorChoice
  })

  if ok
    $status.text('✓ Saved').removeClass('error')
    setTimeout (=> @_closeSettings(domEl); @_renderTokenRing(domEl)), 600
  else
    $status.text('Failed to save').addClass('error')

_autoResize: (domEl) ->
  $input = @_cacheDom(domEl).aiInput
  return unless $input?.length
  return if $input.prop('disabled')
  el = $input[0]
  scroll = el.scrollTop
  el.style.height = 'auto'
  el.style.height = Math.min(110, Math.max(28, el.scrollHeight + 2)) + 'px'
  el.scrollTop = scroll

_resetInput: (domEl) ->
  $input = @$dom?.aiInput ? $(domEl).find('#ai-input')
  $input.val('')
  @_autoResize(domEl)

afterRender: (domEl) ->
  $d = @_cacheDom(domEl)
  @_showError($d.aiStatus, 'Could not read tasks. Check access to todo.yaml and refresh.') if @_initialReadError
  @_loadStoredConfig()
  @_loadTokenUsage (usage) =>
    @_renderTokenRing(domEl)
  @_bindEvents(domEl)

_openTaskEditor: (domEl, state) ->
  $root = $(domEl)
  $form = $root.find('#task-editor')
  state.snapshot = @_cachedContent ? ""
  @_taskEditor = state

  title = switch state.kind
    when 'edit' then 'Edit Task'
    when 'subtask' then 'New Sub-task'
    when 'section' then 'New Category'
    else 'New Task'
  isEdit = state.kind == 'edit'
  isSection = state.kind == 'section'
  $form.find('#task-editor-title').text(title)
  $form.find('#task-editor-text-label').text(if isSection then 'Category name' else 'Task')
  $form.find('#task-editor-save').text(if isEdit then 'Save' else 'Add').prop('disabled', false)
  $form.find('#task-editor-status').text('')
  $form.find('#task-editor-text').val(state.text ? '')
  $form.find('#task-editor-details').toggle(isEdit)

  if isEdit
    $form.find('#task-editor-priority').val(state.priority ? '')
    $form.find('#task-editor-due').val(state.due ? '')
    $sections = $form.find('#task-editor-section').empty()
    sections = @parseTodo(state.snapshot).sections
    hasInbox = sections.some((section) -> section.line >= 0 and section.title.toLowerCase() == 'inbox')
    $sections.append($('<option>').val(-1).text(if hasInbox then 'Inbox (uncategorized)' else 'Inbox'))
    for section in sections when section.allow_add != false and section.line != -1
      $sections.append($('<option>').val(section.line).text(section.title))
    $sections.val(String(state.sectionLine))
    unless $sections.val()?
      $sections.append($('<option>').val(state.sectionLine).text(state.section ? 'Inbox'))
      $sections.val(String(state.sectionLine))

  $root.find('#task-editor-overlay').addClass('visible')
  $root.find('.todo-container').attr('inert', '')
  $form.find('#task-editor-text')[0].focus()

_closeTaskEditor: (domEl) ->
  source = @_taskEditor?.source
  @_taskEditor = null
  $(domEl).find('#task-editor-overlay').removeClass('visible')
  $(domEl).find('.todo-container').removeAttr('inert')
  source.focus() if source and domEl.contains(source)

_submitTaskEditor: (domEl) ->
  state = @_taskEditor
  return unless state
  $form = $(domEl).find('#task-editor')
  $error = $form.find('#task-editor-status').text('')
  if state.snapshot != (@_cachedContent ? "")
    $error.text('The task list changed. Reopen this form to save your edit.')
    return

  $text = $form.find('#task-editor-text')
  nextText = $text.val().trim()
  unless nextText
    $error.text(if state.kind == 'section' then 'Enter a category name.' else 'Enter a task.')
    $text[0].focus()
    return
  if state.kind == 'section' and !@parseSectionHeader("# #{nextText}")
    $error.text('The category name needs more than # or =.')
    return

  lines = @getCachedLines()
  switch state.kind
    when 'edit'
      $due = $form.find('#task-editor-due')
      due = $due.val().trim()
      if due and due != state.due and @formatDueDate(due).status == 'unknown'
        $error.text('Enter a valid date in YYYY-MM-DD format.')
        $due[0].focus()
        return
      priority = $form.find('#task-editor-priority').val() ? ''
      sectionLine = Number($form.find('#task-editor-section').val())
      nextLines = @_editTask(lines, state.id, {text: nextText, priority, due, sectionLine})
    when 'task'
      nextLines = @_addTask(lines, state.sectionLine, nextText)
    when 'subtask'
      nextLines = @_addSubTask(lines, state.id, nextText)
    when 'section'
      nextLines = @_addSection(lines, nextText)

  content = (nextLines ? lines).join('\n')
  if state.kind == 'section' and content == state.snapshot
    $error.text('A category with that name already exists.')
    return
  @_closeTaskEditor(domEl)
  @saveAndRefresh(content, domEl) if content != state.snapshot

_refreshData: (domEl) ->
  @_readData (err, output) =>
    if err
      @_showError(@_cacheDom(domEl).aiStatus, 'Could not refresh tasks. Check access to todo.yaml.')
    else
      @update(output, domEl)

_bindEvents: (domEl) ->
  # --- Input bar: auto-resize ---
  $(domEl).on 'input', '#ai-input', (e) =>
    @_autoResize(domEl)

  # --- Input bar: keyboard shortcuts ---
  $(domEl).on 'keydown', '#ai-input', (e) =>
    return if e.originalEvent?.isComposing or e.keyCode == 229
    inputEl = $(e.currentTarget)
    key = e.key
    code = e.keyCode

    if key == 'Enter' or code == 13
      if e.shiftKey then return
      e.preventDefault()
      val = inputEl.val().trim()
      return if val.length == 0
      @callAI(val, domEl)
      return

    if key == 'Escape' or code == 27
      e.preventDefault()
      @_resetInput(domEl)
      @_historyIndex = -1
      @_draftBeforeHistory = ""
      return

    return if e.shiftKey or e.altKey or e.metaKey or e.ctrlKey
    input = inputEl[0]
    value = input.value
    caret = input.selectionStart
    return if caret != input.selectionEnd

    if key == 'ArrowUp' and @_commandHistory.length > 0 and !value.slice(0, caret).includes('\n')
      e.preventDefault()
      if @_historyIndex == -1
        @_draftBeforeHistory = inputEl.val()
        @_historyIndex = @_commandHistory.length - 1
      else if @_historyIndex > 0
        @_historyIndex--
      inputEl.val(@_commandHistory[@_historyIndex] ? "")
      setTimeout((=>
        inputEl[0].selectionStart = inputEl.val().length
        @_autoResize(domEl)
      ), 0)
      return

    if key == 'ArrowDown' and @_historyIndex != -1 and !value.slice(caret).includes('\n')
      e.preventDefault()
      if @_historyIndex < @_commandHistory.length - 1
        @_historyIndex++
        inputEl.val(@_commandHistory[@_historyIndex] ? "")
      else
        @_historyIndex = -1
        inputEl.val(@_draftBeforeHistory)
      setTimeout((=> @_autoResize(domEl)), 0)
      return

  # --- Send button ---
  $(domEl).on 'click', '#ai-send-btn', (e) =>
    e.stopPropagation()
    val = $(domEl).find('#ai-input').val().trim()
    return if val.length == 0
    @callAI(val, domEl)

  # --- Settings panel ---
  $(domEl).on 'click', '.settings-btn-icon', (e) =>
    e.stopPropagation()
    @_openSettings(domEl)

  $(domEl).on 'click', '#settings-close, #settings-cancel', (e) =>
    e.stopPropagation()
    @_closeSettings(domEl)

  $(domEl).on 'click', '#settings-save', (e) =>
    e.stopPropagation()
    @_saveSettingsFromUI(domEl)

  $(domEl).on 'click', '#settings-reset', (e) =>
    e.stopPropagation()
    $status = $(domEl).find('#settings-status')
    $reset = $(e.currentTarget)
    if $reset.data('confirming')
      @_resetStoredConfig()
      @AI_CONFIG.apiUrl = "https://api.minimaxi.com/v1/chat/completions"
      @AI_CONFIG.apiKey = ""
      @AI_CONFIG.model = "MiniMax-M2.5-highspeed"
      @TOKEN_CONFIG.monthlyBudget = 1000000
      @_editorChoice = null
      $reset.data('confirming', false).text('Reset')
      $status.text('✓ Reset to defaults').removeClass('error')
      @_openSettings(domEl)
      setTimeout (=> @_closeSettings(domEl); @_renderTokenRing(domEl)), 800
    else
      $reset.data('confirming', true).text('Click again to confirm')
      $status.text('Click Reset again to confirm').removeClass('error')
      setTimeout (=> $reset.data('confirming', false).text('Reset') if $reset.data('confirming')), 3000

  $(domEl).on 'click', '#settings-overlay', (e) =>
    if e.target == e.currentTarget then @_closeSettings(domEl)

  $(domEl).on 'click', '#setting-api-key-eye', (e) =>
    e.stopPropagation()
    $input = $(domEl).find('#setting-api-key')
    if $input.attr('type') == 'password'
      $input.attr('type', 'text')
      $(e.currentTarget).text('🙈')
    else
      $input.attr('type', 'password')
      $(e.currentTarget).text('👁')

  $(domEl).on 'keydown', '.settings-input', (e) =>
    return if e.originalEvent?.isComposing or e.keyCode == 229
    if e.key == 'Enter' or e.keyCode == 13
      e.preventDefault()
      @_saveSettingsFromUI(domEl)
    if e.key == 'Escape' or e.keyCode == 27
      e.preventDefault()
      @_closeSettings(domEl)

  # --- Task operations ---
  $(domEl).on 'click', '.checkbox', (e) =>
    e.stopPropagation()
    $task = $(e.currentTarget).closest('.task-item')
    id = $task.data('id')
    moveFocus = document.activeElement == e.currentTarget and e.originalEvent?.detail == 0
    if moveFocus
      peer = $task.next('.task-item').data('id') ? $task.prev('.task-item').data('id')
    lines = @getCachedLines()
    lines = @toggleLine(lines, id)
    @saveAndRefresh lines.join('\n'), domEl
    if moveFocus
      next = domEl.querySelector(".task-item[data-id='#{peer ? id}'] .checkbox")
      next?.focus({preventScroll: peer?})

  $(domEl).on 'click', '.delete-btn', (e) =>
    e.stopPropagation()
    id = $(e.currentTarget).closest('.task-item').data('id')
    @_saveWithUndo(@_deleteTask(@getCachedLines(), id), 'Task removed', domEl)

  $(domEl).on 'submit', '#task-editor', (e) =>
    e.preventDefault()
    @_submitTaskEditor(domEl)

  $(domEl).on 'click', '.task-editor-cancel', =>
    @_closeTaskEditor(domEl)

  $(domEl).on 'click', '#task-editor-overlay', (e) =>
    @_closeTaskEditor(domEl) if e.target == e.currentTarget

  $(domEl).on 'keydown', '#task-editor', (e) =>
    return if e.originalEvent?.isComposing or e.keyCode == 229
    if e.key == 'Escape' or e.keyCode == 27
      e.preventDefault()
      @_closeTaskEditor(domEl)

  $(domEl).on 'click', '.add-btn', (e) =>
    e.stopPropagation()
    @_openTaskEditor domEl,
      kind: 'task'
      sectionLine: Number($(e.currentTarget).attr('data-section-line'))
      source: e.currentTarget

  $(domEl).on 'click', '.add-sub-btn', (e) =>
    e.stopPropagation()
    taskEl = $(e.currentTarget).closest('.task-item')
    @_openTaskEditor domEl,
      kind: 'subtask'
      id: taskEl.data('id')
      source: e.currentTarget

  $(domEl).on 'click', '.edit-task-btn', (e) =>
    e.stopPropagation()
    taskEl = $(e.currentTarget).closest('.task-item')
    @_openTaskEditor domEl,
      kind: 'edit'
      id: taskEl.data('id')
      text: taskEl.find('.edit-task-btn').text().trim()
      priority: taskEl.attr('data-priority')
      due: taskEl.attr('data-due')
      section: taskEl.attr('data-section')
      sectionLine: Number(taskEl.attr('data-section-line'))
      source: e.currentTarget

  $(domEl).on 'click', '.clear-btn', (e) =>
    e.stopPropagation()
    @_saveWithUndo(@_clearDone(@getCachedLines()), 'Completed tasks cleared', domEl)

  $(domEl).on 'click', '.delete-section-btn', (e) =>
    e.stopPropagation()
    sectionLine = Number($(e.currentTarget).attr('data-section-line'))
    @_saveWithUndo(@_deleteSection(@getCachedLines(), sectionLine), 'Category removed', domEl)

  $(domEl).on 'click', '.undo-btn', (e) =>
    e.stopPropagation()
    @saveAndRefresh(@_undo.previous, domEl) if @_undo and @_undo.next == @_cachedContent

  $(domEl).on 'click', '.refresh-btn', (e) =>
    e.stopPropagation()
    @_refreshData(domEl)

  $(domEl).on 'click', '.add-section-btn', (e) =>
    e.stopPropagation()
    @_openTaskEditor domEl, {kind: 'section', source: e.currentTarget}

  $(domEl).on 'click', '.open-file-btn', (e) =>
    e.stopPropagation()
    @_openFile(domEl)
