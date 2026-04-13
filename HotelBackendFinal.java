import java.util.*;
import java.time.*;
import java.time.format.*;

public class HotelBackendFinal {

    static Scanner sc = new Scanner(System.in);
    static List<User> users = new ArrayList<>();
    static List<PasswordReset> resets = new ArrayList<>();

    public static void main(String[] args) {
        while (true) {
            System.out.println("\n1.Register 2.Login 3.Forgot Password 4.Exit");
            int ch = getInt();

            switch (ch) {
                case 1 -> register();
                case 2 -> login();
                case 3 -> forgotPassword();
                case 4 -> System.exit(0);
            }
        }
    }

    // ================= SAFE INPUT =================
    static int getInt() {
        while (!sc.hasNextInt()) {
            System.out.println("Enter valid number:");
            sc.next();
        }
        return sc.nextInt();
    }

    // ================= NAME =================
    static String name(String field, boolean optional) {
        sc.nextLine();
        while (true) {
            System.out.println("Enter " + field + " Name (alphabets only):");
            String n = sc.nextLine().trim();

            if (optional && n.isEmpty()) return "";
            if (n.matches("[A-Za-z]+")) return n;

            System.out.println("Invalid " + field + " name!");
        }
    }

    // ================= DOB =================
    static LocalDate dob() {
        while (true) {
            System.out.println("Enter DOB (dd/mm/yyyy):");
            String input = sc.next();

            try {
                DateTimeFormatter f = DateTimeFormatter.ofPattern("dd/MM/yyyy");
                LocalDate d = LocalDate.parse(input, f);

                if (d.isAfter(LocalDate.now())) {
                    System.out.println("DOB cannot be future!");
                    continue;
                }

                return d;
            } catch (Exception e) {
                System.out.println("Invalid DOB format!");
            }
        }
    }

    // ================= EMAIL =================
    static String email() {
        while (true) {
            System.out.println("Enter Email:");
            String e = sc.next();

            if (!e.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
                System.out.println("Invalid email format!");
                continue;
            }

            for (User u : users)
                if (u.email.equalsIgnoreCase(e)) {
                    System.out.println("Email already exists!");
                    e = null;
                    break;
                }

            if (e != null) return e;
        }
    }

    // ================= PHONE =================
    static String phone() {
        while (true) {
            System.out.println("Enter Phone (10 digits, not starting with 0):");
            String p = sc.next();

            if (!p.matches("[1-9][0-9]{9}")) {
                System.out.println("Invalid phone!");
                continue;
            }

            for (User u : users)
                if (u.phone.equals(p)) {
                    System.out.println("Phone already exists!");
                    p = null;
                    break;
                }

            if (p != null) return p;
        }
    }

    // ================= PASSWORD =================
    static String password() {
        sc.nextLine();
        while (true) {
            System.out.println("""
Password must contain:
- Min 8 characters
- At least 1 uppercase
- At least 1 lowercase
- At least 1 number
- At least 1 special character
""");

            String p = sc.nextLine();

            if (p.length() >= 8 &&
                    p.matches(".*[A-Z].*") &&
                    p.matches(".*[a-z].*") &&
                    p.matches(".*\\d.*") &&
                    p.matches(".*[!@#$%^&*()].*"))
                return p;

            System.out.println("Invalid password!");
        }
    }

    // ================= REGISTER =================
    static void register() {

        String first = name("First", false);
        String middle = name("Middle (optional)", true);
        String last = name("Last", false);

        LocalDate dob = dob();
        String email = email();
        String phone = phone();
        String pass = password();

        String userID = UUID.randomUUID().toString(); // FIXED uniqueness

        users.add(new User(userID, first, middle, last, dob, email, phone, pass));

        System.out.println("Registered successfully!");
        System.out.println("UserID: " + userID);
    }

    // ================= LOGIN =================
    static void login() {
        System.out.print("Enter Email: ");
        String email = sc.next();

        sc.nextLine();
        System.out.print("Password: ");
        String pass = sc.nextLine();

        for (User u : users) {
            if (u.email.equalsIgnoreCase(email) && u.password.equals(pass)) {
                dashboard(u);
                return;
            }
        }

        System.out.println("Login failed!");
    }

    // ================= FORGOT PASSWORD =================
    static void forgotPassword() {
        System.out.print("Enter Email: ");
        String e = sc.next();

        for (User u : users) {
            if (u.email.equalsIgnoreCase(e)) {

                String token = UUID.randomUUID().toString();
                LocalDateTime expiry = LocalDateTime.now().plusMinutes(5);

                resets.add(new PasswordReset(u.id, token, expiry));

                System.out.println("Reset token sent to email (simulated): " + token);

                sc.nextLine();
                System.out.print("Enter token: ");
                String entered = sc.nextLine();

                for (PasswordReset r : resets) {
                    if (r.token.equals(entered) && r.userId.equals(u.id)) {

                        if (r.expiry.isBefore(LocalDateTime.now())) {
                            System.out.println("Token expired!");
                            return;
                        }

                        System.out.println("Enter new password:");
                        u.password = password();

                        System.out.println("Password reset successful!");
                        return;
                    }
                }

                System.out.println("Invalid token!");
                return;
            }
        }

        System.out.println("Email not found!");
    }

    // ================= DASHBOARD =================
    static void dashboard(User u) {
        while (true) {
            System.out.println("\n1.Payment 2.Feedback 3.Logout");
            int ch = getInt();

            switch (ch) {
                case 1 -> payment();
                case 2 -> feedback(u);
                case 3 -> { return; }
            }
        }
    }

    // ================= PAYMENT =================
    static void payment() {

        sc.nextLine();
        System.out.println("1.UPI 2.Card");
        int ch = getInt();

        sc.nextLine();

        if (ch == 2) {

            System.out.print("Card Number (12 digits): ");
            while (!sc.nextLine().matches("\\d{12}"))
                System.out.println("Invalid card number!");

            System.out.print("Expiry (MM/YY): ");
            while (true) {
                String exp = sc.nextLine();

                if (!exp.matches("(0[1-9]|1[0-2])/\\d{2}")) {
                    System.out.println("Invalid format!");
                    continue;
                }

                int m = Integer.parseInt(exp.substring(0, 2));
                int y = 2000 + Integer.parseInt(exp.substring(3));

                LocalDate now = LocalDate.now();

                if (y < now.getYear() ||
                        (y == now.getYear() && m < now.getMonthValue())) {
                    System.out.println("Card expired!");
                    continue;
                }

                break;
            }

            System.out.print("CVV (3 or 4 digits): ");
            while (!sc.nextLine().matches("\\d{3,4}"))
                System.out.println("Invalid CVV!");

            System.out.print("OTP (6 digits): ");
            while (!sc.nextLine().matches("\\d{6}"))
                System.out.println("Invalid OTP!");
        }

        System.out.println("Payment successful!");
    }

    // ================= FEEDBACK =================
    static void feedback(User u) {

        System.out.print("Rating (1-5): ");
        int r = getInt();

        if (r < 1 || r > 5) {
            System.out.println("Invalid rating!");
            return;
        }

        sc.nextLine();
        System.out.print("Enter comment: ");
        String comment = sc.nextLine().trim(); // CHANGE: Use the comment variable

        System.out.println("Thank you for your feedback! Comment: " + comment);
    }

    // ================= CLASSES =================
    static class User {
        String id, first, middle, last, email, phone, password;
        LocalDate dob;

        User(String id, String f, String m, String l, LocalDate d, String e, String ph, String p) {
            this.id = id;
            first = f;
            middle = m;
            last = l;
            dob = d;
            email = e;
            phone = ph;
            password = p;
        }
    }

    static class PasswordReset {
        String userId, token;
        LocalDateTime expiry;

        PasswordReset(String u, String t, LocalDateTime e) {
            userId = u;
            token = t;
            expiry = e;
        }
    }
}
