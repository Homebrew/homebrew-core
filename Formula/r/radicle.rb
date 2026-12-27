class Radicle < Formula
  desc "Sovereign code forge built on Git"
  homepage "https://radicle.xyz"
  url "https://files.radicle.xyz/releases/latest/heartwood-1.11.0.tar.gz"
  sha256 "0691f4b0f2596e6ad4e821096d32bbabaf2b0a9ab462527a57f0f73de0b6fa3d"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    url "https://files.radicle.xyz/releases/latest/radicle.json"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "fab6862d5b40a43ef1b4d57183f3d8fe2b26d8ab1e1b93dbf97374929d24853c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e2586966819e17f4ec93660fae96691a826557f633bbed5d6fbb437128472a92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b65d945d3fdc7f437a4dc117bcc52fd034e78a89cbaf8a79429bf3332500dc59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "553625d437d3e1259f23f9d0ae8eeb6f44ae7c0fdeab80ff2ebac736bfbee159"
    sha256 cellar: :any,                 arm64_linux:       "03c33c8ed59f3f61e28aae8beec2d186a1f1fbf8dddd0b4976dafab0eebdeb67"
    sha256 cellar: :any,                 x86_64_linux:      "8e840efe161bda6c5083774c141a6a07d421b8f7bb4b6cc3bea7e990d6401ac5"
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
