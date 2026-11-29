class Tmuxp < Formula
  include Language::Python::Virtualenv

  desc "Tmux session manager. Built on libtmux"
  homepage "https://tmuxp.git-pull.com/"
  url "https://files.pythonhosted.org/packages/ba/ec/bb69f35139f4ffc0d9ada23db547fd39e17f8551bfee5313f5e0375ed62b/tmuxp-1.83.0.tar.gz"
  sha256 "25c5a1ead49848864bf0c4aeb5a5f49a16f41a7e82074a58911120d8738f0c31"
  license "MIT"

  bottle do
    manifest_sha256 "32053ce07e9043ba8b55955070af77919a78d75328165902762e7bcb0d279608"
    sha256 cellar: :any, arm64_golden_gate: "5b9960737d9ac92992f0b8a56f78bb7d54709f400f659a5e8ae15ffa5565eefd"
    sha256 cellar: :any, arm64_tahoe:       "eb6a29ee467d63d182ec6ab4da1cc345744c4131f8f78947fe14c5fc759b8bfd"
    sha256 cellar: :any, arm64_sequoia:     "5b19471bad00245d3c6c8407503ba7c19ab9a113835ef7e285e9801401d551f0"
    sha256 cellar: :any, arm64_linux:       "4424cf8a7c1dc88f6c14a38ae4e9400d7a2bbc7f448d50296a1ace3f9e365fc4"
    sha256 cellar: :any, x86_64_linux:      "36b0f8d0d0dc1ee4c487eff88bf32c2c99b24cb63c12cd05c76376c165b05da0"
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
