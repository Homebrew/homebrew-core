class Guichan < Formula
  desc "Small, efficient C++ GUI library designed for games"
  homepage "https://github.com/darkbitsorg/guichan"
  url "https://github.com/darkbitsorg/guichan/releases/download/v0.8.3/guichan-0.8.3.tar.gz"
  sha256 "2f3b265d1b243e30af9d87e918c71da6c67947978dcaa82a93cb838dbf93529b"
  license "BSD-3-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "cc3d9bb78c0e6ce0fd3df7fb6d1aa0481ce5aa013fb987ff9e0686e49ca537f3"
    sha256 cellar: :any, arm64_golden_gate: "42e9d4eb5cdc71c2cd41e19d08cb70bb5da1fdcb851727bcb4486e7cedae32e4"
    sha256 cellar: :any, arm64_tahoe:       "b58f0759a2b96128821d09b2a103f0998d4136b068cc573c093c68c1be924b28"
    sha256 cellar: :any, arm64_sequoia:     "f5b8cd27a199ed1a572f3547b43e34d158cea65d4ffc53a24d8b0dd1b357d11e"
    sha256 cellar: :any, arm64_linux:       "7c99769472e7c8b174dc42a5c1afda1b56cbb82384edde34da90d44ee6aa8be8"
    sha256 cellar: :any, x86_64_linux:      "ceb397d5eb3d8e47679442b4a64d8625e78600e440105c8e1f5284722155570e"
  end

  depends_on "pkgconf" => :test

  on_linux do
    depends_on "libglvnd"
  end

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"helloworld.cpp").write <<~CPP
      #include <guichan.hpp>

      int main(int argc, char **argv)
      {
          gcn::Gui gui;
          gcn::Container container;
          gui.setTop(&container);

          gui.logic();

          return 0;
      }
    CPP

    pkg_config_flags = shell_output("pkg-config --cflags --libs guichan-0.8").chomp.split
    system ENV.cxx, "helloworld.cpp", *pkg_config_flags, "-o", "helloworld"
    system "./helloworld"
  end
end
