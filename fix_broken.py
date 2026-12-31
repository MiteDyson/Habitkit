import json, re

target_files = [
    'lib/screens/stats/stats_screen.dart',
    'lib/widgets/habit_card.dart',
    'lib/widgets/day_detail_sheet.dart',
    'lib/screens/habit/archived_habits_screen.dart',
    'lib/screens/habit/reorder_habits_screen.dart'
]

seen_files = set()

with open(r'C:\Users\SauMi\.gemini\antigravity-ide\brain\0d69b7cd-2f22-43d1-8d52-698a06b0414b\.system_generated\logs\transcript.jsonl', 'r', encoding='utf-8') as f:
    for line in f:
        try:
            data = json.loads(line)
        except:
            continue
        content = data.get('content', '')
        
        if 'File Path:' in content and 'The following code has been modified' in content:
            m = re.search(r'File Path: ile:///c:/Users/SauMi/Documents/JOB%20STUFF/Flutter/test/habitkit_app/([^]+)', content, re.IGNORECASE)
            if m:
                rel_path = m.group(1).replace('%20', ' ').replace('\\', '/')
                if rel_path in target_files and rel_path not in seen_files:
                    lines = content.split('\n')
                    parsed_lines = []
                    for l in lines:
                        m_line = re.match(r'^\d+:\s(.*)$', l)
                        if m_line:
                            parsed_lines.append(m_line.group(1))
                        elif re.match(r'^\d+:$', l):
                            parsed_lines.append('')
                    
                    if parsed_lines:
                        win_path = rel_path.replace('/', '\\')
                        with open(win_path, 'w', encoding='utf-8') as out:
                            out.write('\n'.join(parsed_lines))
                        seen_files.add(rel_path)
                        print(f'RESTORED {rel_path} to {win_path} with {len(parsed_lines)} lines')
