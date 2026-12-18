class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.6.tar.gz"
  sha256 "6d55a479dfd37adf810e213310f0e550de405f4860e0b79e374c3fdfcc18a85e"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "34cad4cde788fee9373078d938ff5f742772d92073ac9f6e3514304eb3949c21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8882b2c77554350942f0625fab7a4308ad8d1c1d76fb86b9fd2b44d730a3ce1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a1fb726fe7f68f73e07d4c48b69543015bbb2199d9ccd59f0a76571de7f538d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "002f9feee044a9466b7594186d5e10d7c9ef37ac7bf6202f91cd792ff91af33f"
    sha256 cellar: :any,                 arm64_linux:       "bad622ee428c38fbbce4e30a81be58faf404c89502b1236ed11b21ab15238e9c"
    sha256 cellar: :any,                 x86_64_linux:      "e65691b81deda9d3430bb5d8cdb0c5b670afddff0e24f168af6ff53a3661236c"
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
