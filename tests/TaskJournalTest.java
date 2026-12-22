package com.coretools.magnet;

import java.nio.file.*;
import java.util.*;

public final class TaskJournalTest {
    private static void check(boolean condition, String label) {
        if (!condition) throw new AssertionError(label);
        System.out.println("PASS " + label);
    }
    public static void main(String[] args) throws Exception {
        TaskSelection a = new TaskSelection("3,1,1", 4, "a\t12\nb\t14");
        TaskSelection b = new TaskSelection("2", 4, "c\t88");
        int[] copy = a.files(); copy[0] = 2;
        check(a.files()[0] == 1 && a.csv.equals("1,3") && a.partial() && a.bytes() == 26 && b.bytes() == 88, "immutable independent snapshots");
        check(a.incomplete(1) && !a.incomplete(2) && TaskSelection.all().files() == null, "partial vs all");
        try { new TaskSelection("4",3,""); throw new AssertionError("out of bounds"); }
        catch (IllegalArgumentException expected) { check(true,"invalid selection rejected"); }
        check(SelectedOutputs.indices(a, Arrays.asList("b","c","a"), Arrays.asList(14L,88L,12L)).equals(Arrays.asList(2,0)), "map actual remote order");
        try { SelectedOutputs.indices(b, Arrays.asList("c","c"), Arrays.asList(88L,88L)); throw new AssertionError("duplicate"); }
        catch (IllegalArgumentException expected) { check(true,"ambiguous names fail closed"); }
        try { SelectedOutputs.indices(a, Collections.singletonList("a"), Collections.singletonList(12L)); throw new AssertionError("missing"); }
        catch (IllegalArgumentException expected) { check(true,"no silent partial success"); }
        Path dir = Files.createTempDirectory("mf-journal-");
        TaskJournal journal = new TaskJournal(dir.toFile());
        String id = UUID.randomUUID().toString(), second = UUID.randomUUID().toString();
        long now = System.currentTimeMillis();
        journal.save(new TaskJournal.Entry(id,"magnet:test",a,"bt",false),now);
        journal.save(new TaskJournal.Entry(second,"magnet:test",b,"webseed",false),now);
        journal.save(new TaskJournal.Entry(id,"magnet:test",a,"bt",true),now);
        Files.write(dir.resolve("active-downloads/broken.json"),new byte[]{123});
        check(new TaskJournal(dir.toFile()).load(now).size() == 2,"distinct tasks survive restart and damaged sibling");
        check(journal.finish(second) && journal.load(now).size() == 1,"cancel one without reviving it");
        TaskJournal.Entry restored = journal.load(now).get(0);
        check(restored.id.equals(id) && restored.paused && restored.preferred.equals("bt") && restored.selection.bytes() == 26,"restore pause, order and selection");
        check(journal.load(now+86400000L).isEmpty() && journal.finish(id),"expired snapshot skipped");
        journal.save(new TaskJournal.Entry(id,"magnet:test",a,"bt",false),now);
        journal.save(new TaskJournal.Entry(second,"magnet:test",b,"webseed",false),now);
        String third = UUID.randomUUID().toString();
        journal.save(new TaskJournal.Entry(third,"magnet:other",b,"bt",false),now);
        TaskStorage.add(dir.resolve("tasks.jsonl").toFile(), Arrays.asList(
                TaskStorage.row("bt","a",12,"file:///a").put("taskId",id),
                TaskStorage.row("webseed","c",88,"file:///c").put("taskId",second)));
        List<TaskJournal.Entry> partial = new ArrayList<>();
        List<TaskJournal.Entry> pending = journal.recover(now, partial);
        check(pending.size() == 1 && pending.get(0).id.equals(third),"never replay a committed output after a crash");
        check(partial.size() == 1 && partial.get(0).id.equals(id),"interrupted multi-file publication is not complete");
        check(journal.load(now).size() == 1, "remove only reconciled snapshots");
    }
}
