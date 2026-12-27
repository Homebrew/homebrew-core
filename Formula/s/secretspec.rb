class Secretspec < Formula
  desc "Declarative secrets management tool"
  homepage "https://secretspec.dev"
  url "https://github.com/cachix/secretspec/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "e7f0cbf293a9ce97b7cb598a168d4f16d24adc8603a0d84a7c6404e52b0ed982"
  license "Apache-2.0"
  head "https://github.com/cachix/secretspec.git", branch: "main"

  bottle do
    manifest_sha256 "0cba6476f2d7ab3f8ede41f4e6d079aa13af934aef8215312384c073c909cafc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28a7eec84590307d90ba9d6758608bbb5f83daa430beddb65190c809a7aea04f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a020227f3ad7d21491730454eeff5d968f0d9ce9fa56136b62b222c1550c6504"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "929273b88c142f927434200acbf4a1d72e17e1c49a24f0b15ad93cde40e7dba7"
    sha256 cellar: :any,                 arm64_linux:       "671659ca0145b0f7013486a1dd487f9a408636ee9f417c55bbda339da0508d21"
    sha256 cellar: :any,                 x86_64_linux:      "b4b22ef5ef64cd70f29b439116135243497d515c70221df81ef635f05945e5f5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "secretspec")
    generate_completions_from_executable(bin/"secretspec", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/secretspec --version")
    system bin/"secretspec", "init"
    assert_path_exists testpath/"secretspec.toml"
  end
end
