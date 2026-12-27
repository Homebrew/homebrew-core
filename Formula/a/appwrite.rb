class Appwrite < Formula
  desc "Command-line tool for Appwrite"
  homepage "https://appwrite.io"
  url "https://github.com/appwrite/sdk-for-cli/archive/refs/tags/29.0.1.tar.gz"
  sha256 "2810555ca1411be96ccb5ea72442b2796bffe4e57fb76382763a1085d038367d"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "fad7eedfbae3f9c555511e58c9a3d7fcc289e10ab26df18969644e0442625790"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "712447f4382310067323474864e93c3271db51490c2475939f49732edec3f0c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "712447f4382310067323474864e93c3271db51490c2475939f49732edec3f0c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "712447f4382310067323474864e93c3271db51490c2475939f49732edec3f0c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9f10100021ec6d7dd54f1c30d49f4d9c7bccd8df49a4e1cb1a07e6eed872f147"
    sha256 cellar: :any,                 x86_64_linux:      "8366ce96c42acb6ea77e6bfc7e495d85883e999a8e0f94761371e1fec4230340"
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
