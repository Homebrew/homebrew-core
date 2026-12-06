class Kubetail < Formula
  desc "Logging tool for Kubernetes with a real-time web dashboard"
  homepage "https://www.kubetail.com/"
  url "https://github.com/kubetail-org/kubetail/archive/refs/tags/cli/v0.18.3.tar.gz"
  sha256 "5381adffd8f92b51144885ac738b72f552fbf209f81450a05212213be6526f1d"
  license "Apache-2.0"
  head "https://github.com/kubetail-org/kubetail.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^cli/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "48e04445380d7c78c0ab01e8462f8745e405d5555ad574f2281fae02bb1b7495"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91cd124b88e629b809e750a5ac076eb79c329d1fdf6249bf368cbb1e99ce0ed4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29064f9f59eeabdc7ec6ccd00d1e44e7a94d34fe6ef514ec41610f58126b37e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0df21dac2b67d80fba4d18594b37663f628eec3f2ca8af83f6d68ffeef428fdb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7b1009db16df1d72e718fc190478c107a222a356b52537d5396a13e4c1fdaa75"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6cd990017777be784dc50f25bb3754c46623b7014ce2c7ace5b23086a3ce3000"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  deny_network_access!

  def fetch
    system "pnpm", "with", "current", "--dir", "apps/web", "fetch", "--ignore-scripts"
    cd "cli" do
      system "go", "mod", "download"
    end
  end

  def install
    inreplace "Makefile" do |s|
      s.gsub! "pnpm install --frozen-lockfile",
              "pnpm --offline with current install --frozen-lockfile"
      s.gsub! "pnpm build",
              "pnpm with current build"
    end
    system "make", "build", "VERSION=#{version}"
    bin.install "bin/kubetail"
    generate_completions_from_executable(bin/"kubetail", shell_parameter_format: :cobra)
  end

  test do
    command_output = shell_output("#{bin}/kubetail serve --test")
    assert_match "ok", command_output

    assert_match version.to_s, shell_output("#{bin}/kubetail --version")
  end
end
