class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.6/pup_3.2.6_source.tar.gz"
  sha256 "3f848fe8a3a9a198e355ba2c8544e341e1b3868b72985df99f4253f17891d067"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "6b98a634774347a8e753fa03272b8699822b6466998eee642844b01b75f0bb51"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8d16e51da3f0940d7465b2437392df0e768359d08ce496bbe0a194023c78bed"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d8adcc27a612a34e9e1de8e37353c8767524a668fa1609ef5536b7c69e437f8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6d732e9fd864935b2dcfa6fe432b51b721d6265584f7d4bdfea6ebe7430b060"
    sha256 cellar: :any,                 arm64_linux:       "348dd0125630f8d0dd759fee80eca595b8270ba8d93bb1fd71b80cffb4d37148"
    sha256 cellar: :any,                 x86_64_linux:      "db1e54add451b8eaa74573a869209e441f89c7ddd2062fc24ce0dbeea5f9d862"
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
