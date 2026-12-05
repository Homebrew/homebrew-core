class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.77.2.tar.gz"
  sha256 "650544e743df3388ab4b602b0302f292b129a60b617ea13f1b8d95f477d64a81"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "683c310334664ff1e2c70c1f122039bc01eba00cf11bb9861ae886c32d4af5f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfb7e59075a53ca0325afad297f8403f85e370dcfa53fd1bff6437653a851c31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "113329ef84ce67a3b54f6ca5b60656ba86b17895ab332415f71372cddec1e607"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7108aa7525d5a1a0e8791a18e712040e336588b6bb9db218a3205aee7974ecac"
    sha256 cellar: :any,                 arm64_linux:       "757de2190626c6cf605ba38d1acd2a820859b9c0af32ac02067297d4e7579692"
    sha256 cellar: :any,                 x86_64_linux:      "390ffa44082e50b91dddc2019482b1b37b6d601c812818b021d1863d28a8f67f"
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
