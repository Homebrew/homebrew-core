class Nmstatectl < Formula
  desc "Command-line tool that manages host networking settings in a declarative manner"
  homepage "https://nmstate.io/"
  url "https://static.crates.io/crates/nmstatectl/nmstatectl-2.2.64.crate"
  sha256 "7e426dc625ef3f3259e403f838d26520e0d3be72108604257f5c1468f248c942"
  license "Apache-2.0"
  head "https://github.com/nmstate/nmstate.git", branch: "base"

  bottle do
    manifest_sha256 "9c57835f6a19d0ec65f42cdd4db8aeb455a26ca7a6a964acd3a1e3af1d5b0b10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad371427d4f1ae1e53aa59df8d5afd23455f8735e2bba0ca66722943a1410a60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e34a2709199c9e7d3285eb45723738ad4f34b9c4baf65dfb7c1bccc3472d507"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89c42e783a48c7826755ac114c9ef59184d77311d2bfee8eb4b6b0ca821e0bc6"
    sha256 cellar: :any,                 arm64_linux:       "62960d00f73174aab00fa7e71204ef12cc8dafdfeb209c779d97057da7f7f15f"
    sha256 cellar: :any,                 x86_64_linux:      "eada0a85a18d26ec5d735f6c9be99a540bc2056f45784d63423fe2b9e52f39c8"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    cd(build.head? ? "rust" : ".") do
      system "cargo", "generate-lockfile" if build.head?
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd(build.head? ? "rust" : ".") do
      if OS.mac?
        args = ["--no-default-features"]
        features = ["gen_conf"]
      end
      system "cargo", "install", *args, *std_cargo_args(path: build.head? ? "src/cli" : ".", features:)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nmstatectl --version")

    assert_match "interfaces: []", pipe_output("#{bin}/nmstatectl format", "{}", 0)
  end
end
