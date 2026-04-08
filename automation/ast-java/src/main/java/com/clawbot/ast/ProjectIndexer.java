package com.clawbot.ast;

import com.github.javaparser.StaticJavaParser;
import com.github.javaparser.ast.CompilationUnit;
import com.github.javaparser.ast.body.*;

import java.io.File;
import java.util.List;

public class ProjectIndexer {

    public static void main(String[] args) throws Exception {

        if (args.length != 1) {
            System.out.println("Usage: java ProjectIndexer <project-root>");
            return;
        }

        File root = new File(args[0] + "/src/main/java");

        scanDirectory(root);
    }

    private static void scanDirectory(File dir) throws Exception {

        for (File file : dir.listFiles()) {

            if (file.isDirectory()) {
                scanDirectory(file);
                continue;
            }

            if (!file.getName().endsWith(".java"))
                continue;

            CompilationUnit cu = StaticJavaParser.parse(file);

            cu.findAll(ClassOrInterfaceDeclaration.class).forEach(clazz -> {

                System.out.println("\nClass: " + clazz.getName());

                List<MethodDeclaration> methods = clazz.getMethods();

                for (MethodDeclaration m : methods) {
                    System.out.println("  Method: " + m.getName());
                }

                clazz.getAnnotations().forEach(a ->
                        System.out.println("  Annotation: @" + a.getName())
                );
            });
        }
    }
}
