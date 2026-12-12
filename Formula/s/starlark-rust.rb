class StarlarkRust < Formula
  desc "Rust implementation of the Starlark language"
  homepage "https://github.com/meta/starlark-rust"
  url "https://static.crates.io/crates/starlark_bin/starlark_bin-0.14.2.crate"
  sha256 "8da629094ce8ae2ce370cbc0842981417eb2d5c146e49951441c7f6926e4a827"
  license "Apache-2.0"
  head "https://github.com/meta/starlark-rust.git", branch: "main"

  bottle do
    manifest_sha256 "7ca3687ff4bd64039f6bbcbd2ef15d6ea66749aa6e6619a6d7e868b0562ed8b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "321e83a199c15b9bb72ab2ab79c834e90cd4507e340a11b8967ce56cefe1647f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3960218659478c9ca5925f26f3594ddd5fffd40c322600253f5b8dc63b0e2ee3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d1a8c6d3e991b2ba5cfb625ab65e103238f65365c6e3be4564490317b5e0bdc6"
    sha256 cellar: :any,                 arm64_linux:       "4f88ce89311083f92c572568659e698aa8f21b4eebd14b2ca890888753b27f0b"
    sha256 cellar: :any,                 x86_64_linux:      "15b43749bfe24319ec8ef23c4cb13b2322bb5d92aae0d6eb7d7e3f4a147145dd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: build.head? ? "starlark_bin" : ".")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/starlark --version")

    (testpath/"test.bzl").write <<~BAZEL
      def hello_world():
          print("Hello, world!")
      hello_world()
    BAZEL

    output = shell_output("#{bin}/starlark --check test.bzl")
    assert_equal "1 files, 0 errors, 0 warnings, 0 advices, 0 disabled", output.chomp
  end
end
