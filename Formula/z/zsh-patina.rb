class ZshPatina < Formula
  desc "Blazingly fast Zsh syntax highlighter"
  homepage "https://github.com/michel-kraemer/zsh-patina"
  url "https://github.com/michel-kraemer/zsh-patina/archive/refs/tags/1.13.0.tar.gz"
  sha256 "dd833f3ef505161bc04e470556e11b61bd990ca227489d27edc0099902726ef9"
  license "MIT"
  head "https://github.com/michel-kraemer/zsh-patina.git", branch: "main"

  bottle do
    manifest_sha256 "fc30db0d48220e558e806b169b43884d731818a3871b6409f8e6c12fd1cef2ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95e9c3ae4c4a24ae3d6ec3729bbd50b9dc774179ee88edc9acb991187dc5b3e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41a7ff5709990b9103c9c3807210a77795db47a30323ae08986e47a65c399112"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "de59eef5f32c209e83eba125121c6ae2c629763a3a3b1a12ccd5c6f9e83a985f"
    sha256 cellar: :any,                 arm64_linux:       "df8b1c19659428cb6265e616e4bfd0b74aaf6d9bee06883af92cbe13eff27baa"
    sha256 cellar: :any,                 x86_64_linux:      "bfa1337a3df3d7980b339b3c282f6e0734a6415f56dfda3aab559a6f4f5f502e"
  end

  depends_on "rust" => :build

  uses_from_macos "zsh" => :test

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "fat"
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "1"

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"zsh-patina", "completion",
      shell_parameter_format: :none, shells: [:zsh])
  end

  def caveats
    <<~EOS
      Initialize zsh-patina at the end of your `.zshrc` file by executing:
        echo 'eval "$(#{opt_bin}/zsh-patina activate)"' >> ~/.zshrc
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zsh-patina --version")

    output = shell_output("zsh -c 'eval \"$(#{bin}/zsh-patina activate)\" && type -w zsh-patina'")
    assert_match "zsh-patina: function", output
  end
end
