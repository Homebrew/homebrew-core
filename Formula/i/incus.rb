class Incus < Formula
  desc "CLI client for interacting with Incus"
  homepage "https://linuxcontainers.org/incus"
  url "https://linuxcontainers.org/downloads/incus/incus-7.8.tar.xz"
  sha256 "522c22e0e8372d0a1c52cc7cdb81af552747582661f5a0cbb4375b97a35c527c"
  license "Apache-2.0"
  head "https://github.com/lxc/incus.git", branch: "main"

  livecheck do
    url "https://linuxcontainers.org/incus/downloads/"
    regex(/href=.*?incus[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "973f39b892cd1c2d9ce66bde6bdacf7338d5549c7dacc2cadd4faaf6f070b2d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2bf7e38286d948fe1daadafed32d4a7ce3941a5a13fd6ec1b57150bf736d2573"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bf7e38286d948fe1daadafed32d4a7ce3941a5a13fd6ec1b57150bf736d2573"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2bf7e38286d948fe1daadafed32d4a7ce3941a5a13fd6ec1b57150bf736d2573"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b9d00e5ab6cac9e214c317987b1b59eddd17c2fb6b718784003ef58a54011b78"
    sha256 cellar: :any,                 x86_64_linux:      "ef9bc6edd624aeb63be818272bee1785b785057bf7bb42ee7f0d3c6f036309b0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/incus"

    generate_completions_from_executable(bin/"incus", shell_parameter_format: :cobra)
  end

  test do
    output = JSON.parse(shell_output("#{bin}/incus remote list --format json"))
    assert_equal "https://images.linuxcontainers.org", output["images"]["Addrs"][0]

    assert_match version.to_s, shell_output("#{bin}/incus --version")
  end
end
