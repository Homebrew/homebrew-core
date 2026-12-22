class Esbonio < Formula
  include Language::Python::Virtualenv

  desc "Language server for working with Sphinx projects"
  homepage "https://github.com/swyddfa/esbonio"
  url "https://files.pythonhosted.org/packages/68/e6/b40e53f2efc28fc18319795800cd3cc1dca6215cf34b55d0183361adebff/esbonio-2.1.0.tar.gz"
  sha256 "7fd6973616c88689800ff3de17ce929c6dfe34fedf6e2c142e2b7ceab8b2ebbd"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "c5ba9d4beae7f5d792dc172737cc4c0bb26004b90fe9cab463c5c629bdc42763"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "425d39d856378c4162a604f48a5713bd59c155377e0211f9f96926b4f821529a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67ddf711d540b159c9647170d4f2c3fec3dc70ce51cd5c69979e3b63894567dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4981c1b2884db8cff5a273dd3965604053b2a1fe48ccb4cb15be8c3aaab0b1fe"
    sha256 cellar: :any,                 arm64_linux:       "57ce5e5f078dd6bcd218d1e8ad68cd51932beebff616b01e162142316c50accd"
    sha256 cellar: :any,                 x86_64_linux:      "e3c31f5596835765c0a4c4ab9b79a2a1b351c47e1b3a17ee0cd206ea7ac3ddd7"
  end

  depends_on "rust" => :build # for platformdirs > python-sbom-backend > uv_build > maturin
  depends_on "python@3.15"

  resource "aiosqlite" do
    url "https://files.pythonhosted.org/packages/4e/8a/64761f4005f17809769d23e518d915db74e6310474e733e3593cfc854ef1/aiosqlite-0.22.1.tar.gz"
    sha256 "043e0bd78d32888c0a9ca90fc788b38796843360c855a7262a532813133a0650"
  end

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "cattrs" do
    url "https://files.pythonhosted.org/packages/23/75/e72b839c3dc869c990b4842f3dba730bdcdf5215f68fc7955edf849a1792/cattrs-26.2.1.tar.gz"
    sha256 "679132bfdc225c5ee40c024fc42519954767c387f950dc6751946c586bccdc6d"
  end

  resource "docutils" do
    url "https://files.pythonhosted.org/packages/7b/23/ea3a45c92502f5ce03735e02bbd9ce2f140817a0768f728cfa7307f7acc5/docutils-0.23.2.tar.gz"
    sha256 "fec9e0c783ddf63dd47727924e28382f5ba2ceae089eb68f150781cd8c4a8bee"
  end

  resource "lsprotocol" do
    url "https://files.pythonhosted.org/packages/e9/26/67b84e6ec1402f0e6764ef3d2a0aaf9a79522cc1d37738f4e5bb0b21521a/lsprotocol-2025.0.0.tar.gz"
    sha256 "e879da2b9301e82cfc3e60d805630487ac2f7ab17492f4f5ba5aaba94fe56c29"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pygls" do
    url "https://files.pythonhosted.org/packages/51/04/6d5571a4963ae8ec2adc958445c40c463c7863fb49ac7af7065729581b9e/pygls-3.0.0.tar.gz"
    sha256 "dc13873fda9b194120d5b0cb30491fdf77b2ff2b59632fd7f17b04b8814dbbd4"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/esbonio --version")

    require "open3"

    request = {
      jsonrpc: "2.0",
      id:      1,
      method:  "initialize",
      params:  { rootUri: nil, capabilities: {} },
    }.to_json

    Open3.popen3(bin/"esbonio", "server") do |stdin, stdout|
      stdin.write "Content-Length: #{request.bytesize}\r\n\r\n#{request}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
