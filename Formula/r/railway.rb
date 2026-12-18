class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.6.tar.gz"
  sha256 "6d55a479dfd37adf810e213310f0e550de405f4860e0b79e374c3fdfcc18a85e"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "c0603cbd785fae94353585ff0126d8e75c6d33fb49b9d05973af4590879b5e35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10bbb26058e7a630930322c2edebf3dd81e49839fca913751e9ceed49e396309"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e745b1c22225041363cffe7d2c39b190c00c7c4b1fdddbfe0d13d1c77af427e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6d0c376b95bb3f1846e46aaafa26c7e78e785a2473d69e03230631153d01874"
    sha256 cellar: :any,                 arm64_linux:       "67af630eac51f3c833d27c7b54fab0644a1dd91f7aec410f206a62c55eed1e72"
    sha256 cellar: :any,                 x86_64_linux:      "4daf874bb112b7de8e27a41838327b036328f4b95380ea37a63835a140263e3d"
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
