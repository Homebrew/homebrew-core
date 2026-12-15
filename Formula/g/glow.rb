class Glow < Formula
  desc "Render markdown on the CLI"
  homepage "https://github.com/charmbracelet/glow"
  url "https://github.com/charmbracelet/glow/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "84e681f919fdbc0d004d4b8bf04bf9ea270de849763f324220264f97ce98e4d6"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "6eeab4d67bf3e42ff59953cf1a052c7c480f9f34f2d561a9c611059e90ea176e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a5dc0c43012a12bf2366a806d43ae3e91b190fd9d9129e5b99535178d68f9429"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a5dc0c43012a12bf2366a806d43ae3e91b190fd9d9129e5b99535178d68f9429"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a5dc0c43012a12bf2366a806d43ae3e91b190fd9d9129e5b99535178d68f9429"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "712d721d40ccc458320d009f9bd38857f14f86205142911f03c1d34e94ad4f2e"
    sha256 cellar: :any,                 x86_64_linux:      "a328afc5c20b862e0546c639f4250c228240a4ead5f6f5c5efd46dba5b81ade9"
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
