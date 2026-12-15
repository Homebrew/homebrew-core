class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.85.0.tar.gz"
  sha256 "876234494680bfdfc06717a9c97f959c81d8accae6f29ded30c982fda010ed35"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "fa25e39d6ae56d5097f06d644773448b483873f2c42e28247b6333a4c6701694"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9898a668ff85c1762279bcbfff3facb47b47fa892deb79b7ce5edcc950fcddf7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1878fac95e356992167a114b8abbe34c70669e5769999143ed56d65094f05ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cf335c609a971331769e0786d8935063d435683827b678637f72952859972db"
    sha256 cellar: :any,                 arm64_linux:       "e4bdc033b253863af87ee4215a2bb1aa60835ca20e3b44004bd465e93023bafd"
    sha256 cellar: :any,                 x86_64_linux:      "1d4539c861bd3b05776d49650291d79765dbf6a8c8fabcbbf4bb3d4a06b445d6"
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
