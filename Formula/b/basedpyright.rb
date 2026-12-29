class Basedpyright < Formula
  desc "Pyright fork with various improvements and built-in pylance features"
  homepage "https://docs.basedpyright.com"
  url "https://registry.npmjs.org/basedpyright/-/basedpyright-1.40.3.tgz"
  sha256 "4909b980a0b0114876f3338afcc2597376a6bf48bd46576efa6d3b51d8fcba8b"
  license "MIT"

  bottle do
    manifest_sha256 "170a81f8a0df0ce66647108acabe8ced35aaed3f099ff77c57b25791f6281ddf"
    sha256 cellar: :any_skip_relocation, all: "f159f92642bf72eb46021796c850c4412554cfe4308b262d4a4bafa0c67c997b"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec/"bin/pyright" => "basedpyright"
    bin.install_symlink libexec/"bin/pyright-langserver" => "basedpyright-langserver"

    # Remove empty folder to make :all bottle
    rm_r libexec/"lib/node_modules/basedpyright/node_modules" if OS.mac?
  end

  test do
    (testpath/"broken.py").write <<~PYTHON
      def wrong_types(a: int, b: int) -> str:
          return a + b
    PYTHON
    output = shell_output("#{bin}/basedpyright broken.py 2>&1", 1)
    assert_match "error: Type \"int\" is not assignable to return type \"str\"", output
  end
end
