class Kool < Formula
  desc "Web apps development with containers made easy"
  homepage "https://kool.dev"
  url "https://github.com/kool-dev/kool/archive/refs/tags/3.11.0.tar.gz"
  sha256 "778c516bba4aa33ffe45182b6340915e87ae7d018a618d0f05c2ead2d9629dc8"
  license "MIT"
  head "https://github.com/kool-dev/kool.git", branch: "main"

  bottle do
    manifest_sha256 "b5d11c3595c7f3ccd2df932e69b0c44729ef0f7e400e17f2c5c0e683ba7ab55a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e5664513c325726a9a901a467c200bf833a7d9e7a3fe7c97c338f5cd9c9545f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e5664513c325726a9a901a467c200bf833a7d9e7a3fe7c97c338f5cd9c9545f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e5664513c325726a9a901a467c200bf833a7d9e7a3fe7c97c338f5cd9c9545f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1ddf382e342ad40b76dcbe22c9192e8f706e3c5dda57f1864f2282c06093ffe8"
    sha256 cellar: :any,                 x86_64_linux:      "de889d2da0fda4bba05663e70a31f28f4e39c9ae05f9e4718f2c4e0524dc4f12"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X kool-dev/kool/commands.version=#{version}")

    generate_completions_from_executable(bin/"kool", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kool --version")
    assert_match "docker doesn't seem to be installed", shell_output("#{bin}/kool status 2>&1", 1)
  end
end
