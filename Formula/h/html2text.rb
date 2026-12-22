class Html2text < Formula
  desc "Advanced HTML-to-text converter"
  homepage "https://gitlab.com/grobian/html2text"
  url "https://gitlab.com/grobian/html2text/-/archive/v2.5.0/html2text-v2.5.0.tar.gz"
  sha256 "763b55c5a10cba36e2fefb47f6e88acb214ef942b983e56ad6bd9ca50ed46d2b"
  license "GPL-2.0-or-later"
  head "https://gitlab.com/grobian/html2text.git", branch: "master"

  bottle do
    manifest_sha256 "23a9ce7c5ac7c7688e1789a47fd97797318ccd67561a3ca55541c4c7156ae6f6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da10ffabe286331d901aaf3c413c67b20e5ea52b86a3415fe9aba1f25fa85daf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c0a634cb2c44ec4a607edaba805a933916b8984f8d6a8b83196f55a6aeba4d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4b20944a6f57b3452be2410a0efcc91ff76205c0b29131b58b4b3fc4fd608a6b"
    sha256 cellar: :any,                 arm64_linux:       "38cf48562115203069dbb5a1feee12ca7296b5ba4c95bd9e84753bfd7d382772"
    sha256 cellar: :any,                 x86_64_linux:      "21ba97079c1db2afad3e4d323e8033964b1524a72359de031df444d32c352399"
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
