import javax.swing.*;
import java.awt.*;
import java.awt.event.*;
import java.io.File;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class LockScreen extends JFrame {

    private final String PIN_CORRECTO = "1234"; 
    private final String TEXTO_SUPERIOR = "SISTEMA EN PROCESO DE DATOS";
    private final String RUTA_IMAGEN = "imagen.jpg"; // Asegúrate de que el archivo existe
    
    private JLabel lblReloj;
    private GraphicsDevice gd = GraphicsEnvironment.getLocalGraphicsEnvironment().getDefaultScreenDevice();
    private boolean pidiendoPin = false;

    public LockScreen() {
        setUndecorated(true);
        setAlwaysOnTop(true);
        setDefaultCloseOperation(JFrame.DO_NOTHING_ON_CLOSE);
        getContentPane().setBackground(Color.BLACK);
        setLayout(new GridBagLayout());

        initUI();

        new Timer(1000, e -> {
            lblReloj.setText(LocalDateTime.now().format(DateTimeFormatter.ofPattern("HH:mm:ss")));
        }).start();

        // Foco persistente
        new Timer(200, e -> {
            if (!pidiendoPin && (!isActive() || !isFocused())) {
                setVisible(true);
                toFront();
                requestFocus();
                if (gd.getFullScreenWindow() != this) gd.setFullScreenWindow(this);
            }
        }).start();

        KeyboardFocusManager.getCurrentKeyboardFocusManager().addKeyEventDispatcher(new KeyEventDispatcher() {
            @Override
            public boolean dispatchKeyEvent(KeyEvent e) {
                return !pidiendoPin;
            }
        });

        addMouseListener(new MouseAdapter() {
            @Override
            public void mouseClicked(MouseEvent e) {
                verificarPin();
            }
        });

        gd.setFullScreenWindow(this);
    }

    private void initUI() {
        GridBagConstraints gbc = new GridBagConstraints();
        gbc.gridx = 0;
        gbc.fill = GridBagConstraints.CENTER;

        lblReloj = new JLabel("--:--:--");
        lblReloj.setForeground(new Color(150, 150, 150));
        lblReloj.setFont(new Font("Monospaced", Font.BOLD, 55));
        gbc.gridy = 0;
        gbc.insets = new Insets(0, 0, 40, 0);
        add(lblReloj, gbc);

        JLabel txtSuperior = new JLabel(TEXTO_SUPERIOR);
        txtSuperior.setForeground(Color.WHITE);
        txtSuperior.setFont(new Font("Segoe UI", Font.BOLD, 36));
        gbc.gridy = 1;
        gbc.insets = new Insets(0, 0, 30, 0);
        add(txtSuperior, gbc);

        // --- SECCIÓN DE IMAGEN MEJORADA ---
        JLabel lblImagen = new JLabel();
        File archivoImg = new File(RUTA_IMAGEN);
        
        if (archivoImg.exists()) {
            ImageIcon icon = new ImageIcon(archivoImg.getAbsolutePath());
            // Si la imagen es muy grande, la escalamos a 400px de ancho
            Image img = icon.getImage().getScaledInstance(400, -1, Image.SCALE_SMOOTH);
            lblImagen.setIcon(new ImageIcon(img));
        } else {
            lblImagen.setText("[ ERROR: No se encuentra imagen.jpg ]");
            lblImagen.setForeground(Color.RED);
            System.out.println("No se encontró la imagen en: " + archivoImg.getAbsolutePath());
        }
        gbc.gridy = 2;
        gbc.insets = new Insets(0, 0, 50, 0);
        add(lblImagen, gbc);

        JProgressBar barra = new JProgressBar();
        barra.setIndeterminate(true);
        barra.setPreferredSize(new Dimension(550, 8));
        barra.setForeground(new Color(226, 6, 19));
        barra.setBackground(new Color(40, 40, 40));
        barra.setBorderPainted(false);
        gbc.gridy = 3;
        gbc.insets = new Insets(0, 0, 20, 0);
        add(barra, gbc);

        JLabel txtAviso = new JLabel("ATENCIÓN: NO DESCONECTE EL TERMINAL NI EXTRAIGA EL USB");
        txtAviso.setForeground(new Color(120, 120, 120));
        txtAviso.setFont(new Font("Segoe UI", Font.BOLD, 16));
        gbc.gridy = 4;
        add(txtAviso, gbc);
    }

    private void verificarPin() {
        pidiendoPin = true;
        JPasswordField pf = new JPasswordField();
        Object[] message = {"PIN DE SEGURIDAD:", pf};
        
        UIManager.put("OptionPane.background", Color.BLACK);
        UIManager.put("Panel.background", Color.BLACK);
        UIManager.put("OptionPane.messageForeground", Color.WHITE);

        SwingUtilities.invokeLater(() -> pf.requestFocusInWindow());

        int option = JOptionPane.showConfirmDialog(this, message, "SEGURIDAD", 
                                                  JOptionPane.OK_CANCEL_OPTION, JOptionPane.PLAIN_MESSAGE);

        if (option == JOptionPane.OK_OPTION && new String(pf.getPassword()).equals(PIN_CORRECTO)) {
            System.exit(0);
        } else {
            pidiendoPin = false;
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new LockScreen());
    }
}