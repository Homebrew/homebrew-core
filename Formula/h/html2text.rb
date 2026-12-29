class Html2text < Formula
  desc "Advanced HTML-to-text converter"
  homepage "https://gitlab.com/grobian/html2text"
  url "https://gitlab.com/grobian/html2text/-/archive/v2.5.1/html2text-v2.5.1.tar.gz"
  sha256 "1085a283489895245e6e9692d5c72b41088783e0efde35a7e25b480ef09ee477"
  license "GPL-2.0-or-later"
  head "https://gitlab.com/grobian/html2text.git", branch: "master"

  bottle do
    manifest_sha256 "4d4bb88170ddb039ca952d78c13dfb14b276a19496c79114ce1bc7f82602f301"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a5a749ad2fe794329f3c51013b8744b1f469a07272ab34cb66fa00e672d15170"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91083cdf47b8b4c806e83c0bd2e5700a00403c6b817658986c2951570afbf9d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53404ed91bb1bdae0ca1c0089c181563f08a35975a710c041aa676db51661f39"
    sha256 cellar: :any,                 arm64_linux:       "c2f18812168edb8ea587b00f9de70569ee4ca401ff5641ee6ec7ee8a1bd4bb2c"
    sha256 cellar: :any,                 x86_64_linux:      "4dca63198296584989707f8a08f1d4ef10d5aa2f2fc37677c2f7239e3e492247"
  end

  depends_on "bison" => :build # System's bison is too old

  uses_from_macos "flex" => :build

  deny_network_access!

  def install
    # libiconv is not linked properly without this
    ENV.append "LDFLAGS", "-liconv" if OS.mac?

    ENV.cxx11
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    path = testpath/"index.html"
    path.write <<~HTML
      <!DOCTYPE html>
      <html>
        <head><title>Home</title></head>
        <body><p>Hello World</p></body>
      </html>
    HTML

    assert_equal "Hello World", shell_output("#{bin}/html2text #{path}").strip
  end
end
