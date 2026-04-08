package com.test;

import java.util.List;
import java.util.ArrayList;

public class StudentController {

    public List<String> getStudents() {
        System.out.println("Modified via AST");
        return List.of();
    }

    public String getTeacher() {
        return "Mr. Sharma";
    }

    public void printHello() {
        System.out.println("Hello");
    }
}
