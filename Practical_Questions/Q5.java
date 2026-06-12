
import java.util.HashSet;
import java.util.Set;

class Solution {

    public static void main(String[] args) {

        int[] arr = {1, 2, 3, 4, 2, 5, 1, 6};

        Set<Integer> seen = new HashSet<>();
        Set<Integer> duplicates = new HashSet<>();

        for (int num : arr) {
            if (!seen.add(num)) {
                duplicates.add(num);
            }
        }

        System.out.println("Duplicate Elements:");

        for (int num : duplicates) {
            System.out.println(num);
        }
    }
}
