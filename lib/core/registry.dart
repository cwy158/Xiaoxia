import '../tools/anniversary.dart';
import '../tools/calculator.dart';
import '../tools/codec.dart';
import '../tools/date_calc.dart';
import '../tools/dice.dart';
import '../tools/lines_tool.dart';
import '../tools/loan.dart';
import '../tools/password.dart';
import '../tools/rmb_upper.dart';
import '../tools/stopwatch_tool.dart';
import '../tools/base_convert.dart';
import '../tools/case_convert.dart';
import '../tools/color_picker.dart';
import '../tools/draw.dart';
import '../tools/grid_cut.dart';
import '../tools/image_compress.dart';
import '../tools/pomodoro.dart';
import '../tools/qr_code.dart';
import '../tools/scoreboard.dart';
import '../tools/timestamp.dart';
import '../tools/unit_convert.dart';
import '../tools/word_count.dart';
import 'tool.dart';

final List<Tool> allTools = [
  Tool(
    id: 'wc',
    name: '字数统计',
    desc: '统计字符、汉字、单词和行数',
    glyph: '字',
    category: ToolCategory.text,
    builder: (_) => const WordCountTool(),
  ),
  Tool(
    id: 'case',
    name: '大小写转换',
    desc: '英文大小写、驼峰、下划线互转',
    glyph: 'Aa',
    category: ToolCategory.text,
    builder: (_) => const CaseConvertTool(),
  ),
  Tool(
    id: 'unit',
    name: '单位换算',
    desc: '长度、重量、温度',
    glyph: '换',
    category: ToolCategory.calc,
    builder: (_) => const UnitConvertTool(),
  ),
  Tool(
    id: 'base',
    name: '进制转换',
    desc: '二、八、十、十六进制互转',
    glyph: '进',
    category: ToolCategory.calc,
    builder: (_) => const BaseConvertTool(),
  ),
  Tool(
    id: 'ts',
    name: '时间戳转换',
    desc: '时间戳与日期时间互转',
    glyph: '时',
    category: ToolCategory.calc,
    builder: (_) => const TimestampTool(),
  ),
  Tool(
    id: 'draw',
    name: '随机抽签',
    desc: '自定义选项，随机抽一个',
    glyph: '签',
    category: ToolCategory.life,
    builder: (_) => const DrawTool(),
  ),
  Tool(
    id: 'pomo',
    name: '番茄钟',
    desc: '专注与休息倒计时',
    glyph: '钟',
    category: ToolCategory.life,
    builder: (_) => const PomodoroTool(),
  ),
  Tool(
    id: 'score',
    name: '计分牌',
    desc: '两队计分，一键加减',
    glyph: '分',
    category: ToolCategory.life,
    builder: (_) => const ScoreboardTool(),
  ),
  Tool(
    id: 'qr',
    name: '二维码生成',
    desc: '文本或链接生成二维码',
    glyph: '码',
    category: ToolCategory.image,
    builder: (_) => const QrCodeTool(),
  ),
  Tool(
    id: 'grid',
    name: '九宫格切图',
    desc: '一张图切成九宫格',
    glyph: '九',
    category: ToolCategory.image,
    builder: (_) => const GridCutTool(),
  ),
  Tool(
    id: 'color',
    name: '取色器',
    desc: '从图片里取颜色值',
    glyph: '色',
    category: ToolCategory.image,
    builder: (_) => const ColorPickerTool(),
  ),
  Tool(
    id: 'zip',
    name: '图片压缩',
    desc: '本地压缩，不上传',
    glyph: '压',
    category: ToolCategory.image,
    builder: (_) => const ImageCompressTool(),
  ),
  Tool(
    id: 'calc',
    name: '计算器',
    desc: '四则运算、括号、百分号',
    glyph: '算',
    category: ToolCategory.calc,
    builder: (_) => const CalculatorTool(),
  ),
  Tool(
    id: 'date',
    name: '日期计算',
    desc: '间隔天数、日期加减',
    glyph: '日',
    category: ToolCategory.calc,
    builder: (_) => const DateCalcTool(),
  ),
  Tool(
    id: 'loan',
    name: '房贷计算',
    desc: '等额本息、等额本金',
    glyph: '贷',
    category: ToolCategory.calc,
    builder: (_) => const LoanTool(),
  ),
  Tool(
    id: 'rmb',
    name: '金额大写',
    desc: '数字金额转中文大写',
    glyph: '元',
    category: ToolCategory.text,
    builder: (_) => const RmbUpperTool(),
  ),
  Tool(
    id: 'codec',
    name: '编码解码',
    desc: 'Base64、URL 编码与解码',
    glyph: '编',
    category: ToolCategory.text,
    builder: (_) => const CodecTool(),
  ),
  Tool(
    id: 'lines',
    name: '文本整理',
    desc: '去重、排序、去空行、反转',
    glyph: '理',
    category: ToolCategory.text,
    builder: (_) => const LinesTool(),
  ),
  Tool(
    id: 'pwd',
    name: '密码生成',
    desc: '随机生成安全的密码',
    glyph: '密',
    category: ToolCategory.life,
    builder: (_) => const PasswordTool(),
  ),
  Tool(
    id: 'stopwatch',
    name: '秒表',
    desc: '计时、计次',
    glyph: '秒',
    category: ToolCategory.life,
    builder: (_) => const StopwatchTool(),
  ),
  Tool(
    id: 'days',
    name: '纪念日',
    desc: '倒数日与已过天数',
    glyph: '念',
    category: ToolCategory.life,
    builder: (_) => const AnniversaryTool(),
  ),
  Tool(
    id: 'dice',
    name: '骰子与硬币',
    desc: '掷骰子、抛硬币、随机数',
    glyph: '骰',
    category: ToolCategory.life,
    builder: (_) => const DiceTool(),
  ),
];
