class Toast < Formula
  desc "Tool for running tasks in containers"
  homepage "https://github.com/stepchowfun/toast"
  url "https://github.com/stepchowfun/toast/archive/refs/tags/v0.48.2.tar.gz"
  sha256 "45fadfadfc7ec64223dfa5a15878a0969ab6d9488471ed0f5b2017ac10d89165"
  license "MIT"
  head "https://github.com/stepchowfun/toast.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "d0e51bbf1730e56fca6cdc678821357d400f0e499233c4077f63e1ca7be1395c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de8af4b6fd62fb73ae92b16384d95b0c3162711a64fb74d68e1789122ea022f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b77813184ec415d5e61c306974a78e6cd705b7abf6c58c102a372cf013a797d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1684385fae4c2fe86eef9cefe7c4fbf8efc769915d4b653ab6388ce86dae4a27"
    sha256 cellar: :any,                 arm64_linux:       "eabdad0ad6a6b333225ff7cc3339a330ea4ae54d4f3979de6dcab34f665fd1a4"
    sha256 cellar: :any,                 x86_64_linux:      "30cabcedfa77067a5633ea3e697b10383a3c6376db65d23feee1a451ea49b726"
  end

  depends_on "rust" => :build

  conflicts_with "libgsm", because: "both install `toast` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "man/toast.1"
  end

  test do
    (testpath/"toast.yml").write <<~YAML
      image: alpine
      tasks:
        homebrew_test:
          description: brewtest
          command: echo hello
    YAML

    assert_match "homebrew_test", shell_output("#{bin}/toast --list")
  end
end
