class Basedpyright < Formula
  desc "Pyright fork with various improvements and built-in pylance features"
  homepage "https://docs.basedpyright.com"
  url "https://registry.npmjs.org/basedpyright/-/basedpyright-1.40.3.tgz"
  sha256 "4909b980a0b0114876f3338afcc2597376a6bf48bd46576efa6d3b51d8fcba8b"
  license "MIT"

  bottle do
    manifest_sha256 "e93db840ae7a6edddcc305ec15a67a02b4ca219cea42ab7c31505a2107462406"
    sha256 cellar: :any_skip_relocation, all: "0bdc6e8daa8f3f14a2e91be79d7ab415fb13a4907be3b04a9418a6fd0ffc8702"
  end

  depends_on "node"

  allow_network_access! :build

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
