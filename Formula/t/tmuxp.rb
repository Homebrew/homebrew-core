class Tmuxp < Formula
  include Language::Python::Virtualenv

  desc "Tmux session manager. Built on libtmux"
  homepage "https://tmuxp.git-pull.com/"
  url "https://files.pythonhosted.org/packages/ba/ec/bb69f35139f4ffc0d9ada23db547fd39e17f8551bfee5313f5e0375ed62b/tmuxp-1.83.0.tar.gz"
  sha256 "25c5a1ead49848864bf0c4aeb5a5f49a16f41a7e82074a58911120d8738f0c31"
  license "MIT"

  bottle do
    manifest_sha256 "33fc2c56d9b116d52b701a03fb893a4d36f99b7532322ee989593523efa1f7ba"
    sha256 cellar: :any, arm64_golden_gate: "d19a0bf0a1856cf4d37b707271b8f552c79861af3b673f64be2a9d9117bf8e14"
    sha256 cellar: :any, arm64_tahoe:       "3b7f71752f7c62de2e2385da6bcdd06bfa9a616f6333166dd069d8660787dd56"
    sha256 cellar: :any, arm64_sequoia:     "415ab3c6dcb04082a3d81e4b130ad52e8c57b976542c9de66601aa9d3fa2527a"
    sha256 cellar: :any, arm64_linux:       "d60004970b63f2956ab6dfea0e27f66bfbbd60613002e6f4242cf155a735999b"
    sha256 cellar: :any, x86_64_linux:      "1ff70f4bbc15dff66895b88dff3563735f94a6ba4206b452e9758434e19bfbf2"
  end

  depends_on "libyaml"
  depends_on "python@3.15"
  depends_on "tmux"

  resource "libtmux" do
    url "https://files.pythonhosted.org/packages/75/96/f2b02bae053cf269af7296a881cf3dda96789e10d52d6351a141d50e1688/libtmux-0.69.0.tar.gz"
    sha256 "44ec3c985884aed01351a26db10da4ddcec9ef0ff9dfe2fb55fefc597ac76a59"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tmuxp --version")

    (testpath/"test_session.yaml").write <<~YAML
      session_name: 2-pane-vertical
      windows:
      - window_name: my test window
        panes:
          - echo hello
          - echo hello
    YAML

    system bin/"tmuxp", "debug-info"
    system bin/"tmuxp", "convert", "--yes", "test_session.yaml"
    assert_path_exists testpath/"test_session.json"
  end
end
