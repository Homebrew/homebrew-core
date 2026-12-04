class Vhs < Formula
  desc "Your CLI home video recorder"
  homepage "https://github.com/charmbracelet/vhs"
  url "https://github.com/charmbracelet/vhs/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "96b1bc01eace8c6264172378be1dc3990fee555e013c5f7a1505018bc17dede5"
  license "MIT"
  head "https://github.com/charmbracelet/vhs.git", branch: "main"

  bottle do
    manifest_sha256 "9077ed751bb9165ba348a8716d112b2e6b0dcc18114502df712f8ad6b5e25c34"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44931c00291fb70d4b3318180c13abbe265a4a72bc0a31de52c3ce061e571329"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44931c00291fb70d4b3318180c13abbe265a4a72bc0a31de52c3ce061e571329"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44931c00291fb70d4b3318180c13abbe265a4a72bc0a31de52c3ce061e571329"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd0ac332142761a9b59a9dac9edc5ef58e94ec7dab63b13aaa34ea56b201a887"
    sha256 cellar: :any,                 x86_64_linux:      "78760a3b1b09c830ad4ae6149522ad4a7f5166d5c6989e747bd29e7a03b680bc"
  end

  depends_on "go" => :build
  depends_on "ffmpeg"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    (man1/"vhs.1").write Utils.safe_popen_read(bin/"vhs", "man")

    generate_completions_from_executable(bin/"vhs", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.tape").write <<~TAPE
      Output test.gif
      Type "Foo Bar"
      Enter
      Sleep 1s
    TAPE

    system bin/"vhs", "validate", "test.tape"

    assert_match version.to_s, shell_output("#{bin}/vhs --version")
  end
end
