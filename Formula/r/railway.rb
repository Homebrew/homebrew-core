class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.80.3.tar.gz"
  sha256 "80584016bd6a1289835c1015f07f8c012b15d62312ba173dfeb170c4ccfd53e3"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "9ca6c05918a0c9a7a0c3ffe0c2b064e6066fd489f62317b545b83e586d90ca28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b4ed6292a84d47c2a26107f001708c0c77cc8f088aaedf4645417ff7143ce70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0849b8c08e2a5e2bca8ab227e5d56bc1a10ecba0cc4346e509a16bbe1e2c9880"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "902283def50d43844b98715a60bc856b854fb42527e5638c50110d4eeec16f93"
    sha256 cellar: :any,                 arm64_linux:       "70934967f26d0f710b5c3db2c13b40ff06110e2bfe7b8dc5bfa294e221bc5e3b"
    sha256 cellar: :any,                 x86_64_linux:      "1871dfa82ea899b154069c8869b30336554dbf2b88613a1458b7e7dab36b1fca"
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
