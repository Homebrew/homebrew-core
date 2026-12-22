class CargoExpand < Formula
  desc "Show what Rust code looks like with macros expanded"
  homepage "https://github.com/dtolnay/cargo-expand"
  url "https://github.com/dtolnay/cargo-expand/archive/refs/tags/1.0.130.tar.gz"
  sha256 "0b76148a916ea2af5ccd62d259aee5501b99726e9052a1db017ab1763893ecc9"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/cargo-expand.git", branch: "master"

  bottle do
    manifest_sha256 "49fdf8be17b63bcd02948a37ed5cc4e3c312cc39c267d6c1a6462560a30f858e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e45b7dd100fc06a6ef0fbf51465d6a7c7fd7c47c9c18d4101076f0a721b3452f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd9e87445ec22e1b07ede3da69933e3f8b82c887868cf68671c3bd7ead48541e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c8e408106a46b5a4955f3becc46db7812715ef475f09800d3e4e5210be053b9"
    sha256 cellar: :any,                 arm64_linux:       "f2ec6a4eeb4446af14e20742c0ebeaa87370e143b26f73007ceb4ecde3d33fd5"
    sha256 cellar: :any,                 x86_64_linux:      "6af6770d032ba78ae5323f4fb7ec75fc194bdc1cd1bcddc5b4e9c3f75950e323"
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
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "stable"

    system "cargo", "new", "hello_world", "--lib"
    cd "hello_world" do
      output = shell_output("cargo expand 2>&1")
      assert_match "use std::prelude", output
    end
  end
end
