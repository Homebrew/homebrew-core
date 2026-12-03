class Breezy < Formula
  include Language::Python::Virtualenv

  desc "Version control system implemented in Python with multi-format support"
  homepage "https://www.breezy-vcs.org/"
  url "https://files.pythonhosted.org/packages/ab/12/9b9553863e02da1751fca5f84c151c202dc6f7380767c5cf62619313c3aa/breezy-3.3.26.tar.gz"
  sha256 "754b07b62046ddd03925ee8b110155a9a55cca20c10c483583676527966c71e4"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://github.com/breezy-team/breezy.git", branch: "main"

  bottle do
    manifest_sha256 "df9aec02d36deef3d968ac099b02c7bc942c5ab70f264daa323c4cbf8752aa6c"
    sha256 cellar: :any, arm64_golden_gate: "be38c53fd004b973554b5e7126324877101cc140b0d65e9389a349ff9d8cd8c7"
    sha256 cellar: :any, arm64_tahoe:       "b8d35dbe190aec28d40e7ff6fb7e8870ac3db858aa43df2a9e028335681aeffd"
    sha256 cellar: :any, arm64_sequoia:     "c844ee436fc7077e47243789d91eb5bfe09b1e7acfe4ca45e3cc27fa3bde4235"
    sha256 cellar: :any, arm64_linux:       "025a786b7bbcc888f54ba7a1b9ed4b7bf0f07888f58d04dc8bf7f9185b526f45"
    sha256 cellar: :any, x86_64_linux:      "947163767111b99686106fc31f12bdc5f51f980509a54425f3439870d7f5a622"
  end

  depends_on "gettext" => :build
  depends_on "rust" => :build
  depends_on "libyaml"
  depends_on "python@3.15"

  resource "catalogus" do
    url "https://files.pythonhosted.org/packages/e9/70/d88303967b16fd7f937a281fe9899ea5c34602296d8a6a07bb188acaf218/catalogus-0.1.2.tar.gz"
    sha256 "0737aced12078b67e9ef5c0cd5fda0a8c14fd6007a83c1e4c1930a2245e2bd9a"
  end

  resource "configobj" do
    url "https://files.pythonhosted.org/packages/f5/c4/c7f9e41bc2e5f8eeae4a08a01c91b2aea3dfab40a3e14b25e87e7db8d501/configobj-5.0.9.tar.gz"
    sha256 "03c881bbf23aa07bccf1b837005975993c4ab4427ba57f959afdd9d1a2386848"
  end

  resource "dulwich" do
    url "https://files.pythonhosted.org/packages/cd/2f/4ca7c65c6f2f91df18982945a98216421bea467732d8ac8dffb150ec5e5f/dulwich-1.2.22.tar.gz"
    sha256 "be6ec253943069b5393f7f8c21dcb3f2aea784329829c74fbcc39d98a99f3bb0"
  end

  resource "fastbencode" do
    url "https://files.pythonhosted.org/packages/ac/be/21ea2218a70d634a32cd1c8be2c11624cfcfeaeec14016f04187a394f6b1/fastbencode-0.3.12.tar.gz"
    sha256 "a0d403f3122aae24d34d2682665e505925bba7a6d3246da482b7a2a9cdcea8fe"
  end

  resource "merge3" do
    url "https://files.pythonhosted.org/packages/41/f7/5c8c25a763bf630cc26a466c86bb336ee2ed607e459c6d12dac20a6d3aad/merge3-1.0.0.tar.gz"
    sha256 "4a8251068cdb2c1aba76d31ae6aff5e6a47c79a1ee1071d5a58f37bf09f2a790"
  end

  resource "patiencediff" do
    url "https://files.pythonhosted.org/packages/bd/ca/7d530d7bf5e3094f86a67b9698045ccb86fc122f2ed024472ee9f6dc55c6/patiencediff-1.0.2.tar.gz"
    sha256 "bfeca9984ba88fd36745b64e1271a52b407a2919ecdd6aee850d0374a16e3457"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/e3/05/b17359e1cefb4f909b5e40b1b90a496d987258916dbbf88e842c729f510e/urllib3-2.8.0.tar.gz"
    sha256 "63bf2ead4c879426ebf22ef2a781eeb4aa3b4ae798a0435506f8687fd5bb9b63"
  end

  resource "vcsgraph" do
    url "https://files.pythonhosted.org/packages/ee/03/5cdc1f74eff7a8532c1f28a789dddfa0984f5f392c08d67e96608c557639/vcsgraph-0.3.3.tar.gz"
    sha256 "db2100058c50784c3d24984920ceefe61b951e915cb483ffafa116fdfc18cea2"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    bin.each_child do |f|
      f.unlink
      f.write_env_script libexec/"bin"/f.basename, PATH: "#{libexec}/bin:$PATH"
    end

    # Replace bazaar with breezy
    bin.install_symlink "brz" => "bzr"
  end

  test do
    whoami = "Homebrew <homebrew@example.com>"
    system bin/"brz", "whoami", whoami
    assert_match whoami, shell_output("#{bin}/brz whoami")

    # Test bazaar compatibility
    system bin/"brz", "init-repo", "sample"
    system bin/"brz", "init", "sample/trunk"
    touch testpath/"sample/trunk/test.txt"
    cd "sample/trunk" do
      system bin/"brz", "add", "test.txt"
      system bin/"brz", "commit", "-m", "test"
    end

    # Test git compatibility
    system bin/"brz", "init", "--git", "sample2"
    touch testpath/"sample2/test.txt"
    cd "sample2" do
      system bin/"brz", "add", "test.txt"
      system bin/"brz", "commit", "-m", "test"
    end
  end
end
