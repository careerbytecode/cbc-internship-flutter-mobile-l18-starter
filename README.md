

## Tags (pull request 3 by Asha)
Tag any saved item and find items by tag (lib/tags.dart):

    addTag(7, 'Urgent');     // -> [urgent]
    tagsOf(7);               // -> [urgent]
    find('urgent');          // -> [7]

Tags are the same in any case ('Urgent' = 'urgent'), at most 10 per item.
