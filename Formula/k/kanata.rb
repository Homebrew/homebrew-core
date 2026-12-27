class Kanata < Formula
  desc "Cross-platform software keyboard remapper for Linux, macOS and Windows"
  homepage "https://github.com/jtroo/kanata"
  url "https://github.com/jtroo/kanata/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "d5545d186acdf640bb28fded0f178f42897bdd86ee050ce9c0794cec8a8367be"
  license "LGPL-3.0-only"
  head "https://github.com/jtroo/kanata.git", branch: "main"

  bottle do
    manifest_sha256 "2e8777dbb2e6d217245924d92484f14f81bb4029da436e202e73b81629de3487"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "94597cf8c2a0fd8f822f0adeb1d42641654cc9e59e233d58d45dc47d60ea4ad7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e545e24bed54b5876888ec711a6daa7d190809c380bd9c58b1b55e353ed45ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d49c102f416e052c0844c380f6a9a3468c631f63a02f7e9c70ca67592da2ba4"
    sha256 cellar: :any,                 arm64_linux:       "1863e50dd22093bdafa118e1c4fea86655277bc46e0c16ab8ff81237b562c68c"
    sha256 cellar: :any,                 x86_64_linux:      "626a7f35f0a745d5b9bfd2c7c32455ca8072757a264b35b14699e0fa056c5f33"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "systemd" # for libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  service do
    run [opt_bin/"kanata", "--no-wait", "--cfg", "#{Dir.home}/.config/kanata/kanata.kbd"]
    keep_alive true
    require_root true
    working_dir Dir.home
    environment_variables PATH: std_service_path_env
    log_path var/"log/kanata.log"
    error_log_path var/"log/kanata.log"
  end

  test do
    (testpath/"kanata.kbd").write <<~LISP
      (defsrc
        caps grv         i
                    j    k    l
        lsft rsft
      )

      (deflayer default
        @cap @grv        _
                    _    _    _
        _    _
      )

      (deflayer arrows
        _    _           up
                    left down rght
        _    _
      )

      (defalias
        cap (tap-hold-press 200 200 caps lctl)
        grv (tap-hold-press 200 200 grv (layer-toggle arrows))
      )
    LISP

    system bin/"kanata", "--check"
  end
end
