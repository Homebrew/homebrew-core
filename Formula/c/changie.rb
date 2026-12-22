class Changie < Formula
  desc "Automated changelog tool for preparing releases"
  homepage "https://changie.dev/"
  url "https://github.com/miniscruff/changie/archive/refs/tags/v1.27.0.tar.gz"
  sha256 "bfce6851a4d58da8b15c4a7b68dbad49772275701978afaa6332efdf84712add"
  license "MIT"
  head "https://github.com/miniscruff/changie.git", branch: "main"

  bottle do
    manifest_sha256 "ff6035d3b5554f8607de162d2f78ade10462f8a7ba165d10b29a25cfe93de540"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b60ac2c251f970047b2b5294343fd6de5779108c08f41db01a2128a9b30feb8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b60ac2c251f970047b2b5294343fd6de5779108c08f41db01a2128a9b30feb8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b60ac2c251f970047b2b5294343fd6de5779108c08f41db01a2128a9b30feb8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f97a38e55f6c7ac513cbc44cb9da66964c8cf7feba0c2d060fd02690fd369e9c"
    sha256 cellar: :any,                 x86_64_linux:      "1e0f2a7c7a10708ca74620309e7aaa1865830d242c35297df368ea9d24c99883"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")

    generate_completions_from_executable(bin/"changie", shell_parameter_format: :cobra)
  end

  test do
    system bin/"changie", "init"
    assert_match "All notable changes to this project", (testpath/"CHANGELOG.md").read

    assert_match version.to_s, shell_output("#{bin}/changie --version")
  end
end
