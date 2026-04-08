package com.clawbot.ast;

import java.nio.file.Path;
import java.nio.file.Paths;

public class AstModifier {

    public static void main(String[] args) throws Exception {

        if (args.length != 3) {
            System.out.println("Usage: <projectRoot> <fromPackage> <toPackage>");
            System.exit(1);
        }

        Path projectRoot = Paths.get(args[0]);
        String fromPackage = args[1];
        String toPackage = args[2];

        System.out.println("Creating backup...");
        Path backup = BackupManager.createBackup(projectRoot);
        System.out.println("Backup created at: " + backup);

        System.out.println("Starting project-wide refactor...");
        ProjectRefactorEngine.execute(projectRoot, fromPackage, toPackage);

        System.out.println("Refactor completed.");
    }
}
