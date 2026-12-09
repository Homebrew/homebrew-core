class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.79.0.tar.gz"
  sha256 "5de17cb860d203dda47d5eb923ec74fe305382f8a61f26f4172f2973452a536b"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "c4996e550dc6c93915584c53d02f6f38e8b3cf15783939ca58dc5abc073c7193"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b46913e5a4ea25f49791a80632ad259ced1bab9377134d6a59e13ffc898e64e3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e08b1028ca3fc565b0cac9a473f76442b54e1a580096994268fa304b4133839"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "01d782b3e7129ab64448606bac3a7f47a569ad5f3453c8c1caa6fc4282a549a1"
    sha256 cellar: :any,                 arm64_linux:       "0cb71012b0118472739170bd58e4bb0e942cc2c9d0e0b72abb1c38363a5f2728"
    sha256 cellar: :any,                 x86_64_linux:      "f83dffcd9d24011d7166589dc80de4b328fa9f9396012f70fe60efea800f33c0"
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
