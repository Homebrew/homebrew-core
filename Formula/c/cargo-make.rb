class CargoMake < Formula
  desc "Rust task runner and build tool"
  homepage "https://sagiegurari.github.io/cargo-make/"
  url "https://github.com/sagiegurari/cargo-make/archive/refs/tags/0.38.2.tar.gz"
  sha256 "573f58495a9a34b55bf5f7ab49f545bccdcc4aecde817abbc4583b1a58fb52a8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7b62d55e8d42d85ff17bec148a5a23d3f7884a0f845015c9d4191091d9d50144"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64be91a70086fb9de4f5aec3a6f5e19811ea4c0128d2138672d00eb40fb04afb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e09ec08f1bdc9689eba00c9ed76c3839964c5289f82e3e2185ff29d6e8a979e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "416975c2da7c9d6ec0c33fe2f0e122db01a6ffbba9feea3719c96b4c8cda4b9d"
    sha256 cellar: :any,                 arm64_linux:       "c7f80903bd96cbc3246d4f1e4e12560fdde7aacb8a2faaf9b996afa41de6444f"
    sha256 cellar: :any,                 x86_64_linux:      "76fbabd57336ade804b18458d75013f396f28f4080bd4ada27faf36cb47b8b10"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    text = "it's working!"
    (testpath/"Makefile.toml").write <<~TOML
      [tasks.is_working]
      command = "echo"
      args = ["#{text}"]
    TOML

    assert_match text, shell_output("cargo make is_working")
    assert_match text, shell_output("#{bin}/cargo-make make is_working")
    assert_match text, shell_output("#{bin}/makers is_working")
  end
end
