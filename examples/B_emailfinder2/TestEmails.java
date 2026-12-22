public class TestEmails {

    public static boolean compare(String text1, String text2) {
        return java.util.Objects.equals(text1, text2);
    }

    public static void main(String[] args) {

        String cadena1 = "Hola";
        String cadena2 = "Hola";

        boolean resultat = compare(cadena1, cadena2);

        System.out.println("Els textos són iguals? " + resultat);
    }
}