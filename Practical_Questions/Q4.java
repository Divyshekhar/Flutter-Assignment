class Solution {

    public static String reverse(String str) {
        char[] result = new char[str.length()];

        int j = 0;

        for (int i = str.length() - 1; i >= 0; i--) {
            result[j++] = str.charAt(i);
        }

        return new String(result);
    }

    public static void main(String[] args) {
        String str = "hello";

        System.out.println(reverse(str));
    }
}