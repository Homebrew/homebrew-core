class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.18.0.tar.gz"
  sha256 "a543794c026ad521fe46a27889b0c53e175ed6e5c4ad7e25549e76e3cf9cf8db"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "6dbfd00b6c7e17d84b36ae0f8b4cde1bdba23b813b5da760479c27e0765eef30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1a49b97900fd66dffa906ceb2d51eda56e95c7925a4d8d4aa3457a9ff4dd465"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02f44bc09af9371848473557b70affd7955b4a585bea482769dd943e599eebac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "20fcfb469045f5b371b1ddbca9a66bfd4cbe4efc3c18196ca0e78802ee8c8a03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "177bb40940bc05390f0c29549c61de7062bd39db8e4e5e3802dc34a58964ba51"
    sha256 cellar: :any,                 x86_64_linux:      "0cf47488075f3ef3f46fa23f7969154c974cc470abd3f245dc18c97721ba1584"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
