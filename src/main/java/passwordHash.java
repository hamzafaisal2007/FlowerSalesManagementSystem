import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
public class passwordHash {


        public static void main(String[] args) {
            System.out.println(new BCryptPasswordEncoder().encode("Ali@123"));
        }

}
