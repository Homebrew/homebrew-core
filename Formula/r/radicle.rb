class Radicle < Formula
  desc "Sovereign code forge built on Git"
  homepage "https://radicle.xyz"
  url "https://files.radicle.xyz/releases/latest/heartwood-1.12.0.tar.gz"
  sha256 "787dd5b6831d45ab4743ccb002ee11fe86bc801ed1679be739744931851edc20"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    url "https://files.radicle.xyz/releases/latest/radicle.json"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "db56a463a35aa17d47f95dcfed5aeba349f93d8ba910b5b88f48a99f1ed55f9e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6592956903022c11fe1a66bd1c7088bd032e65817f1fc0a0a8d26119c21a1f07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b903d4a33eff5b7a5fc5a74a8485bcb8fcc944c300c0097ad07e9941cdfccde"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8efbff52aca753bbd2799d7c6b9e80427866afbbe397345ca41b4cc943448a56"
    sha256 cellar: :any,                 arm64_linux:       "aa472a57b6ed04c5afbd65f2eb299962ebcc677e9820a32c3cde79c52525d8b8"
    sha256 cellar: :any,                 x86_64_linux:      "fd2456737d64ef27623bc73dc690f9a0a2d403df396c101f6ec77c3ed1bba303"
  end

  depends_on "asciidoctor" => :build
  depends_on "rust" => :build
  depends_on "git" # Needs at least git 2.47.0

  on_linux do
    depends_on "openssh"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RADICLE_VERSION"] = version.to_s

    %w[radicle-cli radicle-node radicle-remote-helper].each do |bin|
      system "cargo", "install", *std_cargo_args(path: "crates/#{bin}")
    end

    generate_completions_from_executable(bin/"rad", "completion")

    system "asciidoctor", "-b", "manpage", "-d", "manpage", "*.1.adoc"
    man1.install Dir["*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rad version")
    assert_match version.to_s, shell_output("#{bin}/radicle-node --version")

    assert_match "Your Radicle DID is", pipe_output("#{bin}/rad auth --alias homebrew --stdin", "homebrew", 0)
    assert_match "\"repos\": 0", shell_output("#{bin}/rad stats")
    system bin/"rad", "ls"

    assert_match "a passphrase is required", shell_output(bin/"radicle-node", 1)
  end
end
