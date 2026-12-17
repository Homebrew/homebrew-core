class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.3.tar.gz"
  sha256 "7f789132b5dc19d365df598fd95495ff46b83c19eee378168147a622a1bc2089"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "955437ffef655d09fb759b9b74ff63bf0a9ece5d1fa43cc67a9edffe4291ea4d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a7fe17f398a548a84b079584ee6c09b8d3aa264c265e236d3d6af172c1f165c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f9e95c7c363834c661592fd05f904b6e6e06c39d4235092e6e33204aadf6c98"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d013e747da71797d0d918f74fc86da2dfada0061707a94256b8d92692cc09e3e"
    sha256 cellar: :any,                 arm64_linux:       "958a62ce77532f38be76c2c867945df91dfcdd146e065820ddd412aa3396a755"
    sha256 cellar: :any,                 x86_64_linux:      "3526a5b4690479af0f503cbee165c804b204962428652b7a4f24624a2f5c1d2f"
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
