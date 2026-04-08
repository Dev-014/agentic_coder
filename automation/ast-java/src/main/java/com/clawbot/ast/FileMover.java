package com.clawbot.ast;

import java.io.IOException;
import java.nio.file.*;

public class FileMover {

    public static void movePackageDirectory(Path srcRoot,
                                            String fromPackage,
                                            String toPackage) throws IOException {

        String fromPath = fromPackage.replace(".", "/");
        String toPath = toPackage.replace(".", "/");

        Path oldDir = srcRoot.resolve("src/main/java").resolve(fromPath);
        Path newDir = srcRoot.resolve("src/main/java").resolve(toPath);

        if (Files.exists(oldDir)) {
            Files.createDirectories(newDir.getParent());
            Files.move(oldDir, newDir, StandardCopyOption.REPLACE_EXISTING);
        }
    }
}
