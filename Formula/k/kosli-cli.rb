class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.64.2.tar.gz"
  sha256 "32cc7027030d22dda008d02fc9f48263e3cd219c31d68cc93308e5e992739b4b"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f4e8756b57d36aa9ed1b358b2ae63147ce1a0461d83da18587e46047996a9b05"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02a8b5d046fb44bcf343734455274b2a421c2cb4684c645bede807e650540207"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9605b9500341cf210658678f884ffc10ab612c2af1cab0e262e3f71cdeafb8b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "850b286c899a018e70fa7b471f3e3e1efd98d1b19db4842caeafd14f73cc59c9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2899002f3851b8aa802a7a36a8d61f091150e7da3617b364b84496bc31f7a7bf"
    sha256 cellar: :any,                 x86_64_linux:      "1e7019f8097e15e6e57170af683b40cde93d9e0ee3faa0eb1c0bc05dbf3bc41f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kosli-dev/cli/internal/version.version=#{version}
      -X github.com/kosli-dev/cli/internal/version.gitCommit=#{tap.user}
      -X github.com/kosli-dev/cli/internal/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(output: bin/"kosli", ldflags:), "./cmd/kosli"

    generate_completions_from_executable(bin/"kosli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kosli version")

    assert_match "OK", shell_output("#{bin}/kosli status")
  end
end
