package com.example.studentdirectory.service;

import com.example.studentdirectory.model.Student;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class StudentService {

    private final Map<Long, Student> students = new ConcurrentHashMap<>();
    private final AtomicLong idSequence = new AtomicLong(2);

    public StudentService() {
        students.put(1L, new Student(1L, "Alex Kim", "alex.kim@example.com", "Computer Science"));
        students.put(2L, new Student(2L, "Sara Patel", "sara.patel@example.com", "Information Systems"));
    }

    public List<Student> getAll() {
        List<Student> result = new ArrayList<>(students.values());
        result.sort(Comparator.comparing(Student::getId));
        return result;
    }

    public Student getById(Long id) {
        return students.get(id);
    }

    public Student create(Student student) {
        long nextId = idSequence.incrementAndGet();
        Student created = new Student(nextId, student.getName(), student.getEmail(), student.getCourse());
        students.put(nextId, created);
        return created;
    }

    public boolean delete(Long id) {
        return students.remove(id) != null;
    }
}
