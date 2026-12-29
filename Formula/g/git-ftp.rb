class GitFtp < Formula
  include Language::Python::Virtualenv

  desc "Git-powered FTP client"
  homepage "https://git-ftp.github.io/"
  url "https://files.pythonhosted.org/packages/eb/29/0d3b4189191f7bcc57ffc03579cbf1de8847698d151c3e073291f904521a/git_ftp-2.1.1.tar.gz"
  sha256 "c8127929470bc6f5b32f4d0c72507512551ebda5a5f7a4893e8496e2622faa95"
  license "GPL-3.0-or-later"
  head "https://github.com/git-ftp/git-ftp-py.git", branch: "main"

  bottle do
    rebuild 2
    manifest_sha256 "7f299624e4c84285f4962efd3f250125270ad937822ff4866c1712beb7b6d7b0"
    sha256 cellar: :any_skip_relocation, all: "95470631e72758db4f8eb07739a78f6265c09bcf41da6f69bd8c701f02bed360"
  end

  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build # for bcrypt
  depends_on "cryptography" => :no_linkage
  depends_on "curl"
  depends_on "libsodium" # for pynacl
  depends_on "openssl@4"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "cryptography"

  resource "bcrypt" do
    url "https://files.pythonhosted.org/packages/56/71/ec2b7986aa3de83aa66d64a7e7d151efef639fba5d731b6cb2001d141b3b/bcrypt-5.1.0.tar.gz"
    sha256 "2af663381d5f8846b05b05b375ec6f86f6d483990f4b902e95cf287ed86a8e77"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "invoke" do
    url "https://files.pythonhosted.org/packages/5d/e0/571b6b1a37cc59d0823f08611066d3aeb7a75683aa72626c26ca1f861f34/invoke-3.0.4.tar.gz"
    sha256 "069f7a26d84a1a269979158ed8af142bb57b2ac506e4c07ca9ee6b63bac40206"
  end

  resource "paramiko" do
    url "https://files.pythonhosted.org/packages/76/cb/b1fde76618d84b1acf54d3d03d2b833ba5878afd12b9899346cc080f209d/paramiko-5.1.0.tar.gz"
    sha256 "239b5f9b2a53006cd54f83cf8495ee742083708ead947882c8dd2786de79f39b"
  end

  resource "pycurl" do
    url "https://files.pythonhosted.org/packages/53/41/6314ccca5560f04b928ef865014f54fd8fe57b14bf2cad94e368076e2754/pycurl-7.49.1.tar.gz"
    sha256 "585a18be40347ac9129efa41dec37e7250fb3f204d88be91cee77284e327a899"
  end

  resource "pynacl" do
    url "https://files.pythonhosted.org/packages/d9/9a/4019b524b03a13438637b11538c82781a5eda427394380381af8f04f467a/pynacl-1.6.2.tar.gz"
    sha256 "018494d6d696ae03c7e656e5e74cdfd8ea1326962cc401bcf018f1ed8436811c"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    system "make", "man"
    man1.install "out/git-ftp.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-ftp --version")

    system "git", "init"
    system "git", "commit", "--allow-empty", "--message", "test"
    %w[ftp sftp].each do |protocol|
      url = "#{protocol}://localhost:1/"
      assert_match "Can't access remote '#{url}'", shell_output("#{bin}/git-ftp init #{url} 2>&1", 4)
    end
  end
end
