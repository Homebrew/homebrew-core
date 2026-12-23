class GitPkgsBrief < Formula
  desc "Tool that detects and reports a project's toolchain, configuration, and more"
  homepage "https://github.com/git-pkgs/brief"
  url "https://github.com/git-pkgs/brief/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "f9a0cc15ffbcca14bb4d0024ce478ef90560ce43dd41e69a38315ca79b50de12"
  license "MIT"
  head "https://github.com/git-pkgs/brief.git", branch: "main"

  bottle do
    manifest_sha256 "9d7c05a779d4be01bceaa69d40d145a1d40c6fe3d8481094506f797bee9dbce6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6154023aafc9e0c2bb3411e2a986707a6dd415dbefddd1b5b5e9354baf1183f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6154023aafc9e0c2bb3411e2a986707a6dd415dbefddd1b5b5e9354baf1183f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6154023aafc9e0c2bb3411e2a986707a6dd415dbefddd1b5b5e9354baf1183f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ce5396a65af94b7b87d2803f147d771fe2a8266d05793df3a028f83507cb57a3"
    sha256 cellar: :any,                 x86_64_linux:      "ee3278e278eac405da35d9825e285e34512fbd06a467309708ce841d543ed42b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/git-pkgs/brief.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"brief"), "./cmd/brief"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/brief -version")

    output = shell_output("#{bin}/brief https://github.com/Homebrew/brew")
    assert_match "license_type\": \"BSD-2-Clause\"", output
  end
end
