class JsBeautify < Formula
  desc "JavaScript, CSS and HTML unobfuscator and beautifier"
  homepage "https://beautifier.io"
  url "https://registry.npmjs.org/js-beautify/-/js-beautify-2.1.0.tgz"
  sha256 "e706f0efbdc4eb72e029ced72825151a552627ea4b7e8886ca1723bfd3643905"
  license "MIT"

  bottle do
    manifest_sha256 "39575bf0aca7a6cbfe49dccb2a5568b837b059052c553847640c4dc841c73ab2"
    sha256 cellar: :any_skip_relocation, all: "02a66b67bb41a1406b519068bc1f9d47beb4f9efcb69990f0174e71c36d267d5"
  end

  depends_on "node"

  conflicts_with "jsbeautifier", because: "both install `js-beautify` binaries"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    javascript = "if ('this_is'==/an_example/){of_beautifier();}else{var a=b?(c%d):e[f];}"
    assert_equal <<~EOS.chomp, pipe_output(bin/"js-beautify", javascript)
      if ('this_is' == /an_example/) {
          of_beautifier();
      } else {
          var a = b ? (c % d) : e[f];
      }
    EOS
  end
end
