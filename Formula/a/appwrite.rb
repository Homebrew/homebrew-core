class Appwrite < Formula
  desc "Command-line tool for Appwrite"
  homepage "https://appwrite.io"
  url "https://github.com/appwrite/sdk-for-cli/archive/refs/tags/28.19.0.tar.gz"
  sha256 "c97cb8ed6e6b8572b19ed7a0dc201ae1702307d87b9914805149e5fec4724633"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "e8a5181100a480581797db277e52dfd9460e6c7b3ad971593a6949be68b09af5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0ded6ffcf11e1dd268ca509e68677cb6ebb83d66147008bd2219952d7fc94d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e0ded6ffcf11e1dd268ca509e68677cb6ebb83d66147008bd2219952d7fc94d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0ded6ffcf11e1dd268ca509e68677cb6ebb83d66147008bd2219952d7fc94d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e66afb3b91368061043837e32a51b576691da221cb2f9eca1e6360c5e8b0530"
    sha256 cellar: :any,                 x86_64_linux:      "61b4c564e5d3de37d04f63e9a9496695d522c1c0d63706fb4e5b742b116dd2bc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # `go mod tidy` needs module metadata beyond what `go mod download` fetches
    system "go", "mod", "tidy"
  end

  def install
    # https://github.com/appwrite/sdk-for-cli/blob/4399a3321898f40cf982acbd4859d506c9d4d9f4/.goreleaser.yaml#L19-L22
    system "go", "mod", "tidy"
    system "go", "build", *std_go_args(ldflags: "-X github.com/appwrite/sdk-for-cli/internal/app.Version=#{version}")

    generate_completions_from_executable(bin/"appwrite", "completion")
  end

  test do
    output = shell_output("#{bin}/appwrite client --endpoint http://localhost/v1 2>&1", 1)
    assert_match "Error: invalid endpoint", output

    assert_match version.to_s, shell_output("#{bin}/appwrite --version")
  end
end
