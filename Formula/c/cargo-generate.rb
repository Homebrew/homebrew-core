class CargoGenerate < Formula
  desc "Use pre-existing git repositories as templates"
  homepage "https://github.com/cargo-generate/cargo-generate"
  url "https://github.com/cargo-generate/cargo-generate/archive/refs/tags/v0.26.1.tar.gz"
  sha256 "aca22bdcc79e7a4c67d991b047c28b52657fd4e05c6c86f5d9f53e6a90cf3a7e"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/cargo-generate/cargo-generate.git", branch: "main"

  bottle do
    manifest_sha256 "2f90149bfedff2ceb664e719a7bc7920d76c3c32213cfaa87b2d712580a844a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0153e131ffeff6da20b653d48227d9a3dee2aa5bbfa2f5ed6361e04f9f24f3a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f9f79c13ffa32b7afdd6134e9a039e23ee19e8e782a0d89346bf3551aeb9f71d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "22269b650de01625d4a2606f664469089e49f21be3c6661b9271558a94d5b99a"
    sha256 cellar: :any,                 arm64_linux:       "15445ae1a5139edacb50741f99f0766ce2141e1c8ff6e54803451a22b79d9b3c"
    sha256 cellar: :any,                 x86_64_linux:      "a09afc64e05c3914a64dc7a89e6819bbf2c9be649369901b63fa47f8033055d9"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "No favorites defined", shell_output("#{bin}/cargo-generate gen --list-favorites 2>&1")

    system bin/"cargo-generate", "gen", "--git", "https://github.com/ashleygwilliams/wasm-pack-template",
                                 "--name", "brewtest"
    assert_path_exists testpath/"brewtest"
    assert_match "brewtest", (testpath/"brewtest/Cargo.toml").read
  end
end
