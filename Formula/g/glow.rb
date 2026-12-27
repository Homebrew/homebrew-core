class Glow < Formula
  desc "Render markdown on the CLI"
  homepage "https://github.com/charmbracelet/glow"
  url "https://github.com/charmbracelet/glow/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "84e681f919fdbc0d004d4b8bf04bf9ea270de849763f324220264f97ce98e4d6"
  license "MIT"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "3eb478bba54e5b70d09a09a9baf074e0bba742999413bdd708347aa7a2991ccf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e6fa0c33cbcfbe3c654adb87e00f6924652757dc880fcec485f3d90fd5c1d20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0f01309c8f9dfc763c21b4cd76c58f8cba8d2dbb770c5c0c3365e3b148d15891"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a18236759960519c902c0fa37f3619dd91b10f6e416c606226ded42f0c56f9c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4d3565eb36b843f19054325236de50d33e35e21febf9f6b0fe1874e2144cdb8f"
    sha256 cellar: :any,                 x86_64_linux:      "82f073cebab2063844f5eca759d0dde3284896aae3b45dd7f50f69f3e8664b8a"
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
