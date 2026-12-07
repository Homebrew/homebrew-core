class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.78.0.tar.gz"
  sha256 "f5ba3246b174d4a8f0da62660762540d67201fc80cc5f28099fc44aa6bbba063"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "4d9020c1be37591a3be168107555900907533b4a929498a96e8af11e91693666"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "226aed9ea46f60e7bb4b7426f53638045dc53de757d5f25fdb6efd82d8722900"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cabee1b4587c721e9a10752a7ac1761f724b9a584d54f5b76efde91a75657262"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "370e1350e2eaaa9baf655f8cc5953817277b6bba9f152480ed577756a4f8a0e0"
    sha256 cellar: :any,                 arm64_linux:       "02d37d05f09e9eb0e6bd390e8e45b55f5b52ef8b7b87762b63472692ba488104"
    sha256 cellar: :any,                 x86_64_linux:      "1271e09ceb1a29704eb026a74b08814b33653810f8aa112b4faae3559edc9fe8"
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
