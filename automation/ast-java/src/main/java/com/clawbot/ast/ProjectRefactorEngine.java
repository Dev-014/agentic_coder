package com.clawbot.ast;

import com.github.javaparser.StaticJavaParser;
import com.github.javaparser.ast.CompilationUnit;
import com.github.javaparser.ast.PackageDeclaration;

import java.io.IOException;
import java.nio.file.*;
import java.util.List;

public class ProjectRefactorEngine {

    public static void execute(Path projectRoot,
                               String fromPackage,
                               String toPackage) throws IOException {

        Files.walk(projectRoot)
                .filter(path -> path.toString().endsWith(".java"))
                .forEach(path -> {
                    try {
                        modifyFile(path, fromPackage, toPackage);
                    } catch (IOException e) {
                        throw new RuntimeException(e);
                    }
                });

        FileMover.movePackageDirectory(projectRoot, fromPackage, toPackage);
    }

    private static void modifyFile(Path filePath,
                                   String fromPackage,
                                   String toPackage) throws IOException {

        CompilationUnit cu = StaticJavaParser.parse(filePath);

        // Update package declaration
        cu.getPackageDeclaration().ifPresent(pkg -> {
            if (pkg.getNameAsString().startsWith(fromPackage)) {
                pkg.setName(
                        pkg.getNameAsString().replace(fromPackage, toPackage)
                );
            }
        });

        // Update imports
        cu.getImports().forEach(imp -> {
            if (imp.getNameAsString().startsWith(fromPackage)) {
                imp.setName(
                        imp.getNameAsString().replace(fromPackage, toPackage)
                );
            }
        });

        Files.write(filePath, cu.toString().getBytes());
    }
}
