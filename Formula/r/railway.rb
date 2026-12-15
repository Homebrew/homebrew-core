class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.85.0.tar.gz"
  sha256 "876234494680bfdfc06717a9c97f959c81d8accae6f29ded30c982fda010ed35"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "6151e360b3cb1e22ac05405964486a9026569d9cc88959868be9d4b9c0ff4da8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b234381e2b54521b3281776752048ef66e27b5444cf3eda9987e3dab73c94aed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a48c2b2fee105398b0a6f7582d78b1a0f09402e0dc4018e12563badff7a611dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d6377e503498adaea9cfbe1fdf3847ff920e169e1433615c0a7cb1bda1591b6d"
    sha256 cellar: :any,                 arm64_linux:       "980b338db24c5c88a2a02cd3b7195e6bec0f1d589a90acc16089e101b6f8f25e"
    sha256 cellar: :any,                 x86_64_linux:      "3c209da55dfc22dab28069bc875893a6a7780f5de2f97c0c1f195f4f6d848efa"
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
