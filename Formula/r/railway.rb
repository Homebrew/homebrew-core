class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.1.tar.gz"
  sha256 "13f3e3b4be378f08a887035145a52a465bfafc33047ee1deb91b6dfc63dbe8d9"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "be992efa1e615c954d377bc4916945be520f8371ee66a8a258c53def169adb86"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b7bc006d0ea435e8c4bdd93954464e74fcb7fc4568c7f7a3c6bdc12872d6717"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea9abe6001196823228d511900794c8c758ca4c07a3ece1257525424918beb42"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "380fa5b5e74857c8bab3334a457d6baf3b252e8733c0c9d79ede9a4eedfb41a8"
    sha256 cellar: :any,                 arm64_linux:       "80c538a446ddc8aa5c6a1c15078b056975d40de0b4a4b973aaba4a954f986830"
    sha256 cellar: :any,                 x86_64_linux:      "f351e36bc43be365d3c76603e7d24fb6b82d77d5fbb2a8ebcb1a0308895e40c8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
