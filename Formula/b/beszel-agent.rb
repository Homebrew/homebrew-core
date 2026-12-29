class BeszelAgent < Formula
  desc "Agent for the Beszel lightweight server monitoring platform"
  homepage "https://beszel.dev"
  url "https://github.com/henrygd/beszel.git",
      tag:      "v0.22.0",
      revision: "53cedefe2a58fa75c79c97155a6103a0b5e5f172"
  license "MIT"
  head "https://github.com/henrygd/beszel.git", branch: "main"

  bottle do
    manifest_sha256 "7262db6b3d90fd5cf56d0eaaffba1219aa06d881aa85ac0be0433412c6a153e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbb95d62356361ca94a00a6029f6028af497501cfd6f5c2882194f6801df02ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bbb95d62356361ca94a00a6029f6028af497501cfd6f5c2882194f6801df02ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bbb95d62356361ca94a00a6029f6028af497501cfd6f5c2882194f6801df02ef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "854c787293d55b539d8c6e4cb13f84b5722c86c61177a1aeaca9681523a06983"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9dfe897addfe0c45d14858e58bb9dfe541a2e1e12536ec50ad4a44c1eff6a2ed"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ENV["GOPROXY"] = "off"
    system "go", "build", *std_go_args(tags: "no_self_update"), "./internal/cmd/agent"

    (var/"lib/beszel-agent").mkpath
  end

  service do
    run [opt_bin/"beszel-agent"]
    keep_alive true
    restart_delay 5
    process_type :background
    environment_variables DATA_DIR: var/"lib/beszel-agent"
    log_path var/"log/beszel-agent.log"
    error_log_path var/"log/beszel-agent.log"
  end

  test do
    assert_match "self-update is disabled in this build; use your package manager to update",
                 shell_output("#{bin}/beszel-agent update 2>&1", 1)

    data_dir = testpath/"data"
    data_dir.mkpath
    ENV["DATA_DIR"] = data_dir.to_s

    fingerprint = shell_output("#{bin}/beszel-agent fingerprint").strip
    assert_match(/\A\h{48}\z/, fingerprint)
    assert_equal fingerprint, (data_dir/"fingerprint").read
    assert_equal fingerprint, shell_output("#{bin}/beszel-agent fingerprint").strip

    system bin/"beszel-agent", "fingerprint", "reset"
    refute_path_exists data_dir/"fingerprint"
    assert_equal fingerprint, shell_output("#{bin}/beszel-agent fingerprint").strip
    assert_path_exists data_dir/"fingerprint"
  end
end
