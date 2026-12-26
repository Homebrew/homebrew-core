class Easyp < Formula
  desc "Protocol Buffers toolkit for linting, breaking-change checks and code generation"
  homepage "https://easyp.tech"
  url "https://github.com/easyp-tech/easyp/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "28fbb4839f1197de38410bbd670646283ad4117f9d0c93042ecae8dcf3281e6a"
  license "Apache-2.0"
  head "https://github.com/easyp-tech/easyp.git", branch: "main"

  # Nightly builds are tagged as prereleases, so check the latest release
  # instead of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/easyp-tech/easyp/internal/version.releaseVersion=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/easyp"
    system "go", "build", *std_go_args(ldflags:, output: bin/"easyp-mcp"), "./cmd/easyp-mcp"

    generate_completions_from_executable(bin/"easyp", "completion", shells: [:bash, :zsh])
  end

  test do
    (testpath/"easyp.yaml").write <<~YAML
      version: v1
      linters:
        default: STANDARD
    YAML

    (testpath/"invalidFileName.proto").write <<~PROTO
      syntax = "proto3";
      package examplepb;
    PROTO

    output = shell_output("#{bin}/easyp lint 2>&1", 1)
    assert_match "file name should be lower_snake_case.proto (FILE_LOWER_SNAKE_CASE)", output
    assert_match "package name should have a version suffix (PACKAGE_VERSION_SUFFIX)", output

    assert_match version.to_s, shell_output("#{bin}/easyp --version")
    assert_match version.to_s, shell_output("#{bin}/easyp-mcp --version")
  end
end
