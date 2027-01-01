class Yeet < Formula
  desc "Packaging tool that lets you declare build instructions in JavaScript"
  homepage "https://github.com/TecharoHQ/yeet"
  url "https://github.com/TecharoHQ/yeet/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "16926a51914cacbdeab38b766f189a14ea46cab305f2c30b8be3f4293dd1564b"
  license "MIT"
  head "https://github.com/TecharoHQ/yeet.git", branch: "main"

  bottle do
    manifest_sha256 "329ad83cff54717352b38ad6c6b8e6f39c790ef078763f2e19c480b4558f9f96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c9745ec0aea20751273b8dd58fb179d5501403b17a1ae67446d0608bd8311eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c9745ec0aea20751273b8dd58fb179d5501403b17a1ae67446d0608bd8311eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1c9745ec0aea20751273b8dd58fb179d5501403b17a1ae67446d0608bd8311eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e62e8ff76657cdcfc79d4d4a550cf867a552ec0335801b786a960b8e9b0bd64e"
    sha256 cellar: :any,                 x86_64_linux:      "3c96de08f975d63383d34503a83c7868ee8110e55ac319300efcf8b4e36d1888"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/TecharoHQ/yeet.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/yeet"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yeet -version")

    output = "open yeetfile.js: no such file or directory"
    assert_match output, shell_output("#{bin}/yeet 2>&1", 1)
  end
end
