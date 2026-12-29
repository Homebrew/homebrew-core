class Overtls < Formula
  desc "Simple proxy tunnel for bypassing the GFW"
  homepage "https://github.com/ShadowsocksR-Live/overtls"
  url "https://static.crates.io/crates/overtls/overtls-0.3.19.crate"
  sha256 "df7d20f74b0092595a222cc6d8de368deb8cb210dc059f9fef10b7192a754dee"
  license "MIT"
  head "https://github.com/ShadowsocksR-Live/overtls.git", branch: "master"

  bottle do
    manifest_sha256 "331443e156dc0461b86d1cbe38f1c37722f293e120d0d8509538175da23e7020"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79ab294954f5eb7971cb3bdf9680dba76e80062d6ef190a169811c1849e3246c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e140081107887a892ca86daf718a9a599ddb696fc247215ca687b1b01531441d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00f806f6e8880e075286b901799ccb8ce3b9398962479a0942523fc0a9bcde74"
    sha256 cellar: :any,                 arm64_linux:       "51eb349361594e186d98012d3d31f6f3d8086e8b7f5801412c1b8081af0bde3d"
    sha256 cellar: :any,                 x86_64_linux:      "ea165807b7f4e66d8f13485ce526034da7b31f823b449813e2369e5c73905c7e"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    pkgshare.install "config.json"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/overtls-bin -V")

    output = shell_output("#{bin}/overtls-bin -r client -c #{pkgshare}/config.json 2>&1", 1)
    assert_match "Error: Io(Kind(TimedOut))", output
  end
end
