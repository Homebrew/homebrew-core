class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.3/pup_3.2.3_source.tar.gz"
  sha256 "1fc5ed2647e61fee5ba3469c2201a19c020630604b8d8165a2caec055c41f56c"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "d65778f90b89921e34e79fb596b2e3e69029556b10c33906ac4580817dd7514c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "350540d4ba3d7747512945cb3f607514520cffeedae4a970f88cd369896b53a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "743f4eaa8963df1eaf624b253e731b7e2ad1b7ec003ff5bd34407de62a64ab59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "da8659437ef1d8ba7db2f3837164737630581b1e618536304d3865efe3052393"
    sha256 cellar: :any,                 arm64_linux:       "057bf2e7b31584bb7cc3b9bbe8afdd5443ff669d0fa8345df684017cce33e16a"
    sha256 cellar: :any,                 x86_64_linux:      "0d0c208406901c8099581c3d99bb5be41eaac8bb025f4ff35fd5371ee5a10f34"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
