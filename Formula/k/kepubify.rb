class Kepubify < Formula
  desc "Convert ebooks from epub to kepub"
  homepage "https://pgaskin.net/kepubify/"
  url "https://github.com/pgaskin/kepubify/archive/refs/tags/v5.1.0.tar.gz"
  sha256 "e5475851a9ebff090e56b9a41ec4c65fbb279d1c88775cb289a86fd07a5104fc"
  license "MIT"
  head "https://github.com/pgaskin/kepubify.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(:?\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "be0cfb796ecf90ff309b8f0c353b72de5fd4fc129b5f8698ece4a4d98782b450"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "946098b307a7779c4d7a5ce00378edfbe8717d573006836ef5bccd4d11365fd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "946098b307a7779c4d7a5ce00378edfbe8717d573006836ef5bccd4d11365fd2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "946098b307a7779c4d7a5ce00378edfbe8717d573006836ef5bccd4d11365fd2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f4013b4eaf9b098d338aa95d5bf96da58122a57918a329ea188c73099c9ace0f"
    sha256 cellar: :any,                 x86_64_linux:      "a6fd36c6ee7d4cb89667d14ae9bd69b652687af2add0a423fb75cdad46f37f3e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/pgaskin/kepubify/v#{version.major}/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    pdf = test_fixtures("test.pdf")
    output = shell_output("#{bin}/kepubify #{pdf} 2>&1", 1)
    assert_match "Error: invalid extension", output

    system bin/"kepubify", test_fixtures("test.epub")
    assert_path_exists testpath/"test_converted.kepub.epub"
  end
end
