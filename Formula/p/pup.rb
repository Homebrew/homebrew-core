class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.1.0/pup_3.1.0_source.tar.gz"
  sha256 "bd30c0cfe6b3b690c513f8a5ef0599b954e195d4548a2eb784f9355458055327"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "87eea8b68dd830face41dc72f6425c86dd4574aadd1cf7e331bb80a60db3d76f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "470d12754b1c0ebe5a6c5cea05ef8aaa4ea0e9ba94bd1a5fe52963586b589719"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8924e8f632ffd2315a61dee843a67f0538b807b179ef7f8c0f6b5973d219e64b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0287eca6a91c60971f1669363d8266831166538da6588e875c6b03a1fdf7ab75"
    sha256 cellar: :any,                 arm64_linux:       "d6290be9223d2df950cd4088f9cf47b36436281751ad3dbc936b8697ec2f2fd5"
    sha256 cellar: :any,                 x86_64_linux:      "f4c95c40e921c33bef5d1f7e2242012fca771d985f4549c9175de4f89b68c049"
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
