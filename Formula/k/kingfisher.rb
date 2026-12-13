class Kingfisher < Formula
  desc "MongoDB's blazingly fast secret scanning and validation tool"
  homepage "https://mongodb.github.io/kingfisher/"
  url "https://github.com/mongodb/kingfisher/archive/refs/tags/v2.22.0.tar.gz"
  sha256 "d4ceed8a6ae948a70cfb62750b49a72f3bdf9f5a490ff86dee727ff462a25f71"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "4d6a4d9ff55d03dd82b650183a5e87e64023d4d3c27d18e834869a5723494991"
    sha256 cellar: :any, arm64_golden_gate: "cad195fe2ac8c782d2b15ed661d432c5666ddce1100c4ab515e6454faa63a816"
    sha256 cellar: :any, arm64_tahoe:       "4a50720ec54465d1489efaf0263d297b2067f2f4e7454bef58781e4cbcdf9384"
    sha256 cellar: :any, arm64_sequoia:     "2b442a934bd35d793ba0463d4196c7066cec9e5c5599b7287c35b405d1ec175e"
    sha256 cellar: :any, arm64_linux:       "01ad3f2705881385648b92bd2f846ad436e528b7e9d6b560a7577685a79d6f13"
    sha256 cellar: :any, x86_64_linux:      "53d018ed2e1414fab574d1e1088771b9781072276a7d9d88ff64987579535269"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "vectorscan" => :build # kingfisher-vectorscan uses static library
  depends_on "aws-lc"

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["AWS_LC_SYS_USE_SYSTEM"] = "1"
    ENV["HYPERSCAN_ROOT"] = formula_opt_prefix("vectorscan")
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    args = ["--features=system-alloc"] if OS.mac?
    system "cargo", "install", *args, *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/kingfisher scan --git-url https://github.com/homebrew/.github")
    assert_match "|Findings....................: 0", output
  end
end
