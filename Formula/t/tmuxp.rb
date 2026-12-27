class Tmuxp < Formula
  include Language::Python::Virtualenv

  desc "Tmux session manager. Built on libtmux"
  homepage "https://tmuxp.git-pull.com/"
  url "https://files.pythonhosted.org/packages/fd/ab/f1738d5e2cb4731692071b77403375b8c692bb050c3b69bfdc103b86669f/tmuxp-1.84.0.tar.gz"
  sha256 "eae5eb933e109d829f9f07a6eba10dba3a17e6387da3fe5dce329b5a5b021e83"
  license "MIT"

  bottle do
    manifest_sha256 "1de3a9f038c2469a11100489dea7b35d2fddf130a55dfe4d099d0e0d72eb6aa0"
    sha256 cellar: :any, arm64_golden_gate: "88c8ed4b68d0f4b32403baaf1dff8f24f13fcac77b8728f6f9303e579a1acb6e"
    sha256 cellar: :any, arm64_tahoe:       "5fd37b9a7f232ee18951ed2d9cb5fac66c1bcdc3a841294ed9ab637adf690383"
    sha256 cellar: :any, arm64_sequoia:     "20bd2618f174f417902fe1a1b86491aa2f0edb6c6db27d79b6b211aa3c11647c"
    sha256 cellar: :any, arm64_linux:       "1b017821977620e1e083f2826469416776d48d66a3674547ab33519f22fa9f7b"
    sha256 cellar: :any, x86_64_linux:      "ce48ef8347b3df22aba0d10a0f6759ff98fe3cba5b2d2cc796bfd7137379a901"
  end

  depends_on "libyaml"
  depends_on "python@3.15"
  depends_on "tmux"

  resource "libtmux" do
    url "https://files.pythonhosted.org/packages/51/f1/a44043193fd4c212858cdca04b8e628ce557726bf81f04fdc9765d4c2ac7/libtmux-0.70.0.tar.gz"
    sha256 "1496d6253aea98321a99b5e414f378154967a570ffd1f5dc9f1effaa01f782c3"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  allow_network_access! :build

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
