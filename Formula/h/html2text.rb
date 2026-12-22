class Html2text < Formula
  desc "Advanced HTML-to-text converter"
  homepage "https://gitlab.com/grobian/html2text"
  url "https://gitlab.com/grobian/html2text/-/archive/v2.5.0/html2text-v2.5.0.tar.gz"
  sha256 "763b55c5a10cba36e2fefb47f6e88acb214ef942b983e56ad6bd9ca50ed46d2b"
  license "GPL-2.0-or-later"
  head "https://gitlab.com/grobian/html2text.git", branch: "master"

  bottle do
    manifest_sha256 "d60cf0598d35f683125b0d53800ebd07ce348cf0c52c2cbf7798a12031a2a601"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5997029e165339b76d05406543d4693cbfa04920d172c6b1126012dda2aa1f0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e719fed3a98611bfe8ca70a7b301f6f1a304a56e4f2d4b4dbfecab8ee0bd29a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb724b272c288e009206280fe3371215d25cc67421a131b9dca6e7eafd01b28d"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "f4f030f29d12689fa0eaf0325f31497b468440aba2105ba7e07e70d758925dec"
    sha256 cellar: :any_skip_relocation, sonoma:            "455f23776916aae17d03e1eb7037fc8c513ca3649839248f00bd0110b41d9d65"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4a4a2f5b2a38d767681fdba41f5e8e2e5b8aa761cacde154c4b025af77be193f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "023827730941513938e30fbcd440c0ee215b76abb7a2ac194cb4a56b26dec816"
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
