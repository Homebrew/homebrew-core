class Age < Formula
  desc "Simple, modern, secure file encryption"
  homepage "https://github.com/FiloSottile/age"
  url "https://github.com/FiloSottile/age/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "9f0d15f26b5cc6c8f5770ba7442c3d42196eb8a10f9ac136c8dae06408a74a72"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/FiloSottile/age.git", branch: "main"

  bottle do
    manifest_sha256 "f29ae7dba8d2da797b5c7406ef6896b2281f7a3e63b4c7fd3f5456af6eeccbe0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5b70465cea2b44bb074c7584443c50ce52edac39fa07d5c4593ab585da548dfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b70465cea2b44bb074c7584443c50ce52edac39fa07d5c4593ab585da548dfd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5b70465cea2b44bb074c7584443c50ce52edac39fa07d5c4593ab585da548dfd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b58b470b3d060a61b12edf9c1b6a7280fb2520f0615355bbd0e47c2b80c0e6f"
    sha256 cellar: :any,                 x86_64_linux:      "820c3c3528b2101ed6bc02ddfc2f50b2e693d2e80ba770fbdee89b78c6f21593"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=v#{version}"
    # `extra` contains the age-plugin-{pq,tag,tagpq} compatibility plugins,
    # which add the age v1.3 recipient types to tools linking an older or
    # plugin-only age library (e.g. sops).
    %w[cmd extra].each do |dir|
      (buildpath/dir).each_child(false) do |cmd|
        system "go", "build", *std_go_args(ldflags:, output: bin/cmd), "./#{dir}/#{cmd}"
      end
    end

    man1.install Dir["doc/*.1"]
  end

  test do
    # Ensure age finds this keg's age-plugin-pq even if the keg is unlinked.
    ENV.prepend_path "PATH", bin

    system bin/"age-keygen", "-o", "key.txt"
    pipe_output("#{bin}/age -e -i key.txt -o test.age", "test", 0)
    assert_equal "test", shell_output("#{bin}/age -d -i key.txt test.age")

    # Round-trip through the plugin protocol using age-plugin-pq.
    system bin/"age-keygen", "-pq", "-o", "pq.txt"
    system bin/"age-plugin-pq", "-identity", "-o", "pq-plugin.txt", "pq.txt"
    assert_match "AGE-PLUGIN-PQ-1", (testpath/"pq-plugin.txt").read
    pipe_output("#{bin}/age -e -i pq-plugin.txt -o pq.age", "test pq", 0)
    assert_equal "test pq", shell_output("#{bin}/age -d -i pq-plugin.txt pq.age")

    %w[age-inspect age-plugin-batchpass age-plugin-tag age-plugin-tagpq].each do |cmd|
      assert_equal "v#{version}", shell_output("#{bin}/#{cmd} -version").strip
    end
  end
end
