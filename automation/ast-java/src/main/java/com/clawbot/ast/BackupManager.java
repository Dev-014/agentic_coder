package com.clawbot.ast;

import java.io.IOException;
import java.nio.file.*;
import java.text.SimpleDateFormat;
import java.util.Date;

public class BackupManager {

    public static Path createBackup(Path projectRoot) throws IOException {
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        Path backupDir = Paths.get(projectRoot.toString() + "backup" + timestamp);

        Files.walk(projectRoot).forEach(source -> {
            try {
                Path destination = backupDir.resolve(projectRoot.relativize(source));
                if (Files.isDirectory(source)) {
                    Files.createDirectories(destination);
                } else {
                    Files.copy(source, destination, StandardCopyOption.REPLACE_EXISTING);
                }
            } catch (IOException e) {
                throw new RuntimeException(e);
            }
        });

        return backupDir;
    }
}
