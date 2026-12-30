# shellcheck shell=bash
# TCC built-in command and code dictionary. Format:
# id|category|command|description_zh|arguments_zh|example|template|risk
TCC_DICT_ENTRIES=(
'pwd|路径|pwd|显示当前工作目录|无参数|pwd|pwd|read'
'ls|文件管理|ls|列出目录中的文件和文件夹|-l 详细信息；-a 包含隐藏项；-h 易读容量|ls -lah|ls -lah|read'
'cd|路径|cd|切换当前 shell 的工作目录|目录路径|cd ~|cd "$HOME"|session'
'whoami|系统信息|whoami|显示当前有效用户名|无参数|whoami|whoami|read'
'uname|系统信息|uname|显示系统与内核信息|-a 显示全部信息；-m 显示架构|uname -a|uname -a|read'
'df|存储|df|查看文件系统磁盘空间|-h 易读容量；-T 文件系统类型|df -h|df -h|read'
'du|存储|du|统计目录或文件占用空间|-s 汇总；-h 易读容量|du -sh .|du -sh .|read'
'ps|进程|ps|查看当前进程快照|不同系统参数略有差异|ps|ps|read'
'find|文件管理|find|按条件查找文件和目录|-name 名称；-type f 文件；-type d 目录|find . -maxdepth 2 -type f|find . -maxdepth 2 -type f|read'
'grep|文本处理|grep|按文本或正则表达式搜索内容|-n 行号；-i 忽略大小写；-r 递归|grep -n "TODO" README.md|grep -n "TODO" README.md|read'
'cat|文本处理|cat|输出文件内容|文件路径|cat README.md|cat README.md|read'
'head|文本处理|head|查看文件开头内容|-n 行数|head -n 20 README.md|head -n 20 README.md|read'
'tail|文本处理|tail|查看文件末尾内容|-n 行数；-f 持续跟踪|tail -n 20 README.md|tail -n 20 README.md|read'
'wc|文本处理|wc|统计行数、单词数和字节数|-l 行数；-w 单词数；-c 字节数|wc -l README.md|wc -l README.md|read'
'mkdir|文件管理|mkdir|创建目录|-p 自动创建父目录|mkdir -p ./work|mkdir -p ./work|write'
'cp|文件管理|cp|复制文件或目录|-r 递归；-i 覆盖前询问|cp -i source.txt backup.txt|cp -i source.txt backup.txt|write'
'mv|文件管理|mv|移动或重命名文件|-i 覆盖前询问|mv -i old.txt new.txt|mv -i old.txt new.txt|write'
'rm|文件管理|rm|删除文件或目录，操作不可轻易撤销|-r 递归；-f 强制；慎用|rm -i file.txt|rm -i file.txt|danger'
'chmod|权限|chmod|修改文件权限|数字或符号权限模式|chmod u+x script.sh|chmod u+x script.sh|write'
'git status|开发工具|git status|查看 Git 工作区状态|在仓库目录中运行|git status --short|git status --short|read'
'curl|网络|curl|向 URL 发起网络请求并输出响应|-I 仅请求响应头；-L 跟随跳转|curl -I https://example.com|curl -I https://example.com|network'
'printf|代码片段|printf|格式化输出文本或变量|%s 字符串；%d 整数；\\n 换行|printf hello|printf hello|read'
'变量赋值|Bash 代码|变量赋值|创建并使用 Shell 变量|赋值时不加美元符号；读取时使用美元符号|name=world; printf world|name=world; printf world|read'
'条件判断|Bash 代码|if 条件判断|根据条件执行不同分支|if 条件; then 命令; fi|if test -d HOME; then pwd; fi|if test -d HOME; then pwd; fi|read'
'循环|Bash 代码|for 循环|按列表逐项执行命令|for item in 列表; do 命令; done|for item in a b c; do printf item; done|for item in a b c; do printf item; done|read'
'函数|Bash 代码|函数定义|把一组命令封装为可重复调用的函数|函数名后跟括号和代码块|hello(){ pwd; }; hello|hello(){ pwd; }; hello|read'
);
tcc_dict_find() {
  local query=${1:-} entry id category command description args example template risk
  local found=0
  for entry in "${TCC_DICT_ENTRIES[@]}"; do
    IFS='|' read -r id category command description args example template risk <<< "$entry"
    if [[ -z $query || $id == "$query" || $category == *"$query"* || $command == *"$query"* || $description == *"$query"* ]]; then
      printf '%-12s | %-8s | %s\n' "$id" "$category" "$command — $description"
      found=1
    fi
  done
  [[ $found == 1 ]] || { printf '没有找到匹配项：%s\n' "$query"; return 1; }
}
tcc_dict_show() {
  local wanted=${1:-} entry id category command description args example template risk
  [[ -n $wanted ]] || { printf '用法：tcc dict show <编号>\n' >&2; return 2; }
  for entry in "${TCC_DICT_ENTRIES[@]}"; do
    IFS='|' read -r id category command description args example template risk <<< "$entry"
    if [[ $id == "$wanted" ]]; then
      printf '编号：%s\n类别：%s\n命令：%s\n功能：%s\n参数：%s\n示例：%s\n风险：%s\n' "$id" "$category" "$command" "$description" "$args" "$example" "$risk"
      return 0
    fi
  done
  printf '未知词条：%s\n' "$wanted" >&2
  return 1
}
tcc_dict_command() {
  local action=${1:-list}; shift || :
  case "$action" in
    list) tcc_dict_find "${1:-}" ;;
    search) [[ -n ${1:-} ]] || { printf '用法：tcc dict search <关键词>\n' >&2; return 2; }; tcc_dict_find "$1" ;;
    show) tcc_dict_show "${1:-}" ;;
    *) printf '用法：tcc dict [list [分类]|search <关键词>|show <编号>]\n' >&2; return 2 ;;
  esac
}
tcc_studio() {
  local entry id category command description args example template risk answer file
  local high_risk=0 selected=0
  [[ -d $TCC_CONFIG_DIR ]] || { printf '请先运行 bash install.sh 完成安装。\n' >&2; return 1; }
  file="$TCC_CONFIG_DIR/studio.$$.sh"
  (umask 077; printf '#!/usr/bin/env bash\nset -e\n\n' > "$file") || return 1
  printf 'TCC 命令组装台（输入编号添加，输入 done 完成）\n'
  tcc_dict_find
  while :; do
    printf '\n选择词条编号（done 结束）：'
    IFS= read -r answer || break
    [[ $answer == 'done' ]] && break
    local matched=0
    for entry in "${TCC_DICT_ENTRIES[@]}"; do
      IFS='|' read -r id category command description args example template risk <<< "$entry"
      if [[ $id == "$answer" ]]; then
        printf '%s\n' "$template" >> "$file"
        printf '已加入：%s（%s）[风险：%s]\n' "$command" "$description" "$risk"
        [[ $risk == read || $risk == session ]] || high_risk=1
        selected=$((selected + 1))
        matched=1
        break
      fi
    done
    [[ $matched == 1 ]] || printf '编号不存在，请从列表中选择。\n'
  done
  if [[ $selected == 0 ]]; then
    rm -f "$file"
    printf '没有选择任何条目，已退出。\n'
    return 0
  fi
  if ! bash -n "$file"; then
    printf '语法检查失败；不会执行。文件保留：%s\n' "$file" >&2
    return 1
  fi
  printf '\n语法检查：通过\n组装结果：\n'
  cat "$file"
  printf '\n预跑说明：当前版本进行 Bash 语法预检；不会在隔离环境中模拟命令副作用。\n'
  if [[ $high_risk == 1 ]]; then
    printf '注意：组装内容包含写入、联网或高风险操作，请逐行审阅。\n'
  fi
  printf '如需执行，请输入“授权执行”；其他输入均取消：'
  IFS= read -r answer || answer=
  if [[ $answer == '授权执行' ]]; then
    if [[ $high_risk == 1 ]]; then
      printf '该脚本包含非只读操作。确认已检查影响范围后输入“我已检查风险”：'
      IFS= read -r answer || answer=
      [[ $answer == '我已检查风险' ]] || { printf '已取消执行。\n'; return 0; }
    fi
    printf '即将执行上方脚本。再次输入“确认执行”继续：'
    IFS= read -r answer || answer=
    if [[ $answer == '确认执行' ]]; then
      bash "$file"
    else
      printf '已取消执行。\n'
    fi
  else
    printf '仅完成组装，未执行。脚本保存于：%s\n' "$file"
  fi
}
