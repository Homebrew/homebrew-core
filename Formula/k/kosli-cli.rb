class KosliCli < Formula
  desc "CLI for managing Kosli"
  homepage "https://docs.kosli.com"
  url "https://github.com/kosli-dev/cli/archive/refs/tags/v2.69.0.tar.gz"
  sha256 "98f02e5218917f05863195e0f8d72f5f338f63edcd4a409eea981a0401573856"
  license "MIT"
  head "https://github.com/kosli-dev/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f0d782a9b80ebc8c8c2096a3eb1c14c015df8c498056a9c0f71e7d734bf814c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78f9a7a942df6c57cb1f108ab04a62168e265a3ff78b4dae1d86bc1f9baefe81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88920ba9d1157c65f3e494b555e3c34be8a4a44c6bc9432b62e52cb6e2fe2edd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0554f8e0182e6f9f662e3569094ec1f0db5b7e2a45180cd0250849038d5003a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8e0bef7290746efab6508a2c1113ac07e983f6c9c798108a27b0891355ba490e"
    sha256 cellar: :any,                 x86_64_linux:      "3b3bd2d6d299bd35bef0cc22bffb08bfde09900ee29af36ab2280bae56f820f9"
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
