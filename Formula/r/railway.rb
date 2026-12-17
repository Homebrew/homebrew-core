class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.1.tar.gz"
  sha256 "13f3e3b4be378f08a887035145a52a465bfafc33047ee1deb91b6dfc63dbe8d9"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "ad38d3e85906ba3c24f6f2fc4b453f897ecd864bba66f5dd26fc4eac570c1774"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "027012a9f51f6fff4dda13354a373dd002f63f172bb01835b208f34a23435e99"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8dfa547821ace56db26e9ce003a12e49e09b1142d989fa5913c8140977c7f88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e95759ed745f6424c776b7fbe552fbb2cd2446ab9d877be09cebc50531343892"
    sha256 cellar: :any,                 arm64_linux:       "e9628d047805a6ea6f5728159e538198bf224333392508b9c735e4d5ae5386d6"
    sha256 cellar: :any,                 x86_64_linux:      "1664b776ab54f8a232dafd662c2449b01c9e240a518f0af75773dab1388a75cf"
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
