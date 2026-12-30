class Glow < Formula
  desc "Render markdown on the CLI"
  homepage "https://github.com/charmbracelet/glow"
  url "https://github.com/charmbracelet/glow/archive/refs/tags/v3.1.1.tar.gz"
  sha256 "fd911d7b81962914c8ee47d0a861a3b99bd246a4acfec523b4a6169f89d92499"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "66d3940fa0343e034fdd6c9821a123633e3344390b7b5958146a0a1803415b71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9fb9e206ce65dd4e7d114a8a458c5606faa244fe2ae539861b3c9004b7af7980"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d2c6e69aaa23700aafbdf28ef86a192f4baf3f77fc3aa18f8079e4853936e85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59960ae9f829ed138e799f484978bf61a12945ce00d26b23c1b2c9b042aa6e78"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "809b596bbc288688f2efb753ad2ea60ee5a641ef4c8a2e0bd57199df518ba821"
    sha256 cellar: :any,                 x86_64_linux:      "b69f1d0d67b0bea9da348cec342088cd014a9c36b904a57a774f6c5b5f784ab0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"glow", shell_parameter_format: :cobra)
    (man1/"glow.1").write Utils.safe_popen_read(bin/"glow", "man")
  end

  test do
    test_file = testpath/"test.md"
    test_file.write <<~MARKDOWN
      # header

      **bold**

      ```
      code
      ```
    MARKDOWN

    # failed with Linux CI run, but works with local run
    # https://github.com/charmbracelet/glow/issues/454
    if OS.linux?
      system bin/"glow", test_file
    else
      assert_match "# header", shell_output("#{bin}/glow #{test_file}")
    end
  end
end
