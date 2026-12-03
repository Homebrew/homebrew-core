class Asak < Formula
  desc "Cross-platform audio recording/playback CLI tool with TUI"
  homepage "https://github.com/chaosprint/asak"
  url "https://github.com/chaosprint/asak/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "ef9b0603c9901e497c78763cdb4ccb13a8c730d8a8496b4bbf3371569912e23e"
  license "MIT"
  head "https://github.com/chaosprint/asak.git", branch: "main"

  bottle do
    manifest_sha256 "a9e1346424718fb48a0a4cb9756b69e01c9a9766302217e0179d0f8b78de352e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eaeb73c4130672874bc11afb178f1243db313b6c7e8e0d6b64c0926578519fc4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33b74fd5f3dd1ff1df19a4aec35f4a9274085a591123dfa71725417ebe45e03a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "60aaf418fb073f8855925b3960b26b38193a72f955c5cac2e296dba09f5edc63"
    sha256 cellar: :any,                 arm64_linux:       "664027844e66735b2f1e7f35c3af75b424bed3ba55d0dd8510baad866902bfc8"
    sha256 cellar: :any,                 x86_64_linux:      "03a3241a77148821551e92f16bb86f3ce42704dadd22e4206ad81701bbbbb2a7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "jack" => :no_linkage
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    bash_completion.install "target/completions/asak.bash" => "asak"
    fish_completion.install "target/completions/asak.fish"
    zsh_completion.install "target/completions/_asak"
    man1.install "target/man/asak.1"
  end

  test do
    touch "play.wav"
    output = shell_output("#{bin}/asak play.wav 2>&1", 1)
    assert_match "no suitable format reader found", output

    assert_match version.to_s, shell_output("#{bin}/asak --version")
  end
end
