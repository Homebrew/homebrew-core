class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.3.tar.gz"
  sha256 "7f789132b5dc19d365df598fd95495ff46b83c19eee378168147a622a1bc2089"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "d43dc685392ddae3f4be27d2b74d94de06d140be857147654c6f7ec832153396"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89236ba1b7ab0e9d53bb67d732c8365f4c3224df23705efe50c4211a7ecdff89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "023132ee5b1f6be72970cc1f015ea8b3d03a11142557fcde1c35aed33de5d39e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa53bfdcd29068d977fdb186fe0a86159aeb10ecf18a313742852b715e2315ea"
    sha256 cellar: :any,                 arm64_linux:       "5422046d192acf78f9c1be20568a5c3843311f7ec276e45eb03ce8727108c2dc"
    sha256 cellar: :any,                 x86_64_linux:      "88bfd45e3e3422170340404d0e52dd4497dc9e03d3c946ecbfa68a958714ec76"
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
