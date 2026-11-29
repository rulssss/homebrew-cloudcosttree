class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a real, intentional non-SPDX (proprietary)
  # license, not a placeholder for "unknown."
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.28/cloudcosttree-darwin-arm64"
      sha256 "0de8609b84d9eb5d29e84e14d9d45b66232b1fa5a8b8b62606022058f7d1bfb0"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.28/cloudcosttree-darwin-amd64"
      sha256 "df5ca530ac0908a467b7e410e465c0e2e07b727817dfb94fbc5372be73387d32"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.28/cloudcosttree-linux-arm64"
      sha256 "e95f205703c6049117e563ebbcb759eaf29f34efab6860b27e6670778bff5d84"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.28/cloudcosttree-linux-amd64"
      sha256 "8c93dc72fdea1d95b7571fe0076f0b5bc83c0bd5a84e4b66e4d03430b3bc7b3b"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.28/prices.json"
    sha256 "d3f5b8de85d1dcdcaa131b7b7fbd23258a6917247c59dbab18666c76ed9be7fe"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
