class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.77.3.tar.gz"
  sha256 "034f221835bac27ed1301e5e1d94d0999be2afba093d2fdf2264cfedea708b46"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "31502bc55eb629358fa1fa5d47b2a8e4ac1ce1129aac9ca4d0b88a0f80755e81"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4b0c03a6b76bc16e2216f88e0a95755ba1df97154ec1e068eff6871758364eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0cfa0188ceeba274dc69891a492ce6f79735074ade4c44be99043197c8181ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0cdd67a3b973cfc57b63b95eb1a93063038be465567baa4024166f1b2759ccc6"
    sha256 cellar: :any,                 arm64_linux:       "3c2300861196b31f3b63180fac95a76fd19bc6f96f7a365e8d3ea91a4e8e0ad5"
    sha256 cellar: :any,                 x86_64_linux:      "d693f64ba384e4d2d12b995eccad2018dbbb141a4093a23c7e4fcc9c0ceaaff9"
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
