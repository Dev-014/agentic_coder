package com.clawbot.ast;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.github.javaparser.StaticJavaParser;
import com.github.javaparser.ast.CompilationUnit;
import com.github.javaparser.ast.body.*;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Iterator;
import java.util.Optional;

public class AstEngine {

    public static void main(String[] args) throws Exception {

        if (args.length != 2) {
            System.out.println("Usage: java -jar ast-java.jar <project-root> <operations.json>");
            return;
        }

        String projectRoot = args[0];
        String operationsPath = args[1];

        ObjectMapper mapper = new ObjectMapper();
        JsonNode operations = mapper.readTree(new File(operationsPath));

        if (!operations.isArray()) {
            System.out.println("ERROR: operations.json must be an array.");
            return;
        }

        Iterator<JsonNode> iterator = operations.elements();

        while (iterator.hasNext()) {

            JsonNode op = iterator.next();

            try {

                JsonNode fileNode = op.get("file");
JsonNode classNode = op.get("class");
JsonNode codeNode = op.get("code");
JsonNode typeNode = op.get("type");

if (fileNode == null || classNode == null || codeNode == null || typeNode == null) {
    System.out.println("SKIPPED: Invalid operation JSON -> " + op);
    continue;
}

String relativeFilePath = fileNode.asText();
String className = classNode.asText();
String code = codeNode.asText();

OperationType type;

try {
    type = OperationType.valueOf(typeNode.asText());
} catch (Exception e) {
    System.out.println("SKIPPED: Invalid operation type -> " + typeNode.asText());
    continue;
}

                String filePath = projectRoot + "/" + relativeFilePath;
                File sourceFile = new File(filePath);

                if (!sourceFile.exists()) {
                    System.out.println("ERROR: File not found -> " + filePath);
                    continue;
                }

                CompilationUnit cu = StaticJavaParser.parse(sourceFile);

                Optional<ClassOrInterfaceDeclaration> targetClass =
                        cu.findAll(ClassOrInterfaceDeclaration.class)
                                .stream()
                                .filter(c -> c.getNameAsString().equals(className))
                                .findFirst();

                if (targetClass.isEmpty()) {
                    System.out.println("ERROR: Class not found -> " + className);
                    continue;
                }

                ClassOrInterfaceDeclaration clazz = targetClass.get();

                BodyDeclaration<?> body =
                        StaticJavaParser.parseBodyDeclaration(code);

                switch (type) {

                    case add_field:
                        if (!(body instanceof FieldDeclaration field)) {
                            System.out.println("ERROR: Provided code is not a field.");
                            continue;
                        }

                        String fieldName =
                                field.getVariables().get(0).getNameAsString();

                        if (clazz.getFieldByName(fieldName).isPresent()) {
                            System.out.println("SKIPPED: Field already exists -> " + fieldName);
                            continue;
                        }

                        clazz.addMember(field);
                        System.out.println("SUCCESS: Field added -> " + fieldName);
                        break;

                    case add_method:
                        if (!(body instanceof MethodDeclaration method)) {
                            System.out.println("ERROR: Provided code is not a method.");
                            continue;
                        }

                        String methodName = method.getNameAsString();

                        boolean exists = clazz.getMethodsByName(methodName)
                                .stream()
                                .anyMatch(m -> m.getParameters().size() ==
                                        method.getParameters().size());

                        if (exists) {
                            System.out.println("SKIPPED: Method already exists -> " + methodName);
                            continue;
                        }

                        clazz.addMember(method);
                        System.out.println("SUCCESS: Method added -> " + methodName);
                        break;
                }

                Files.write(Path.of(filePath), cu.toString().getBytes());
                System.out.println("UPDATED FILE -> " + filePath);

            } catch (IllegalArgumentException e) {
                System.out.println("ERROR: Invalid operation type.");
            } catch (Exception e) {
                System.out.println("ERROR processing operation: " + e.getMessage());
            }
        }

        System.out.println("AST modification completed.");
    }
}
