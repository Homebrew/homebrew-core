class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.4/pup_3.2.4_source.tar.gz"
  sha256 "14bf1b3d50358492197143756b61516fc86b7dbe58d033c6e4d00a253fcfca28"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "012001c128f472f38891eb9069a537404f517c143d857c7bc046814c1b0b694a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b404e97825a89124b2697bf649f3b70f60dbbf367a94540d69c80f2992c66619"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "02d946265fa20cfa54f5b9defc649d6f10211302b58d106f69174e382a92f3ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2676ef149ed3cc8fed69c4d2af829331798b7df85e4e3457c48254b29e47c06a"
    sha256 cellar: :any,                 arm64_linux:       "cec1bfa4fb167164ee359b816c4b2911638361a678cede7d54573223b4b7cde4"
    sha256 cellar: :any,                 x86_64_linux:      "754e8e82240aeacf57e011ae6f6c5212cb4b45c8eb7d10cf20d621f326698353"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
