class MinLang < Formula
  desc "Small but practical concatenative programming language and shell"
  homepage "https://min-lang.org"
  url "https://git.sr.ht/~h3rald/min/archive/v1.1.0.tar.gz"
  sha256 "b4628f045b549f6fefc7c7d32a9d327bbb15030190ad0e1874f7b9f1b8e7a862"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "97cd5d95bf7646c7f2db25ae32a4df42e56acbf33a1846a5250a376633861ed7"
    sha256 cellar: :any, arm64_golden_gate: "8b1011fa8143e78f2355dc81df037c6b7c25d99694eac1f0a1e3f223f979c8bf"
    sha256 cellar: :any, arm64_tahoe:       "5942c65c659170183777321c94aefe7ddac2a86e766423f9202d4cea27241bd2"
    sha256 cellar: :any, arm64_sequoia:     "6bfae510e8558c884134accebc976ee5992161362712b59eb1cd9a3ba0910400"
    sha256 cellar: :any, arm64_linux:       "a8a4117f613d9fccfb50b7ee98de338665f6bf8f8b68b1b6fc6d1179e952a9d4"
    sha256 cellar: :any, x86_64_linux:      "f71936808bffdab41c1affab24adae5bde07ff50d325a359445e3d83c735f78b"
  end

  depends_on "nim"
  depends_on "openssl@4"

  on_linux do
    disable! date: "2027-11-13", because: "needs EOL `pcre`"

    depends_on "pcre"
  end

  deny_network_access!

  def fetch
    system "nimble", "install", "--depsOnly"
  end

  def install
    # Remove bundled libraries
    rm_r(["minpkg/vendor/openssl", "minpkg/vendor/pcre"])
    inreplace "minpkg/core/regexutils.nim", 'passL: "-static ', 'passL: "'

    # Link Homebrew OpenSSL in place of the vendored static libraries
    inreplace "min.nims", 'fileExists(hostSslDir & "/libssl.a")', "true"
    inreplace "minpkg/core/sslvendor.nim" do |s|
      s.gsub! 'passL: "-static ', 'passL: "'
      s.sub! "vendorRoot / osDir / archDir", "\"#{formula_opt_lib("openssl@4")}\""
    end

    system "nimble", "build"
    bin.install "min"
  end

  test do
    testfile = testpath/"test.min"
    testfile.write <<~EOS
      sys.pwd sys.ls (fs.type "file" ==) filter '> sort
      puts!
    EOS
    assert_match testfile.to_s, shell_output("#{bin}/min test.min")
  end
end
