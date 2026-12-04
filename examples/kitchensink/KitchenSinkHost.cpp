// SPDX-License-Identifier: MPL-2.0
#include "KitchenSinkHost.h"

#include "FaifoPrint.h"

namespace faifo::kitchensink {

bool KitchenSinkHost::printImage(const QUrl& source, int rotation, const QString& title) const {
    return faifo::printImage(source, rotation, title);
}

} // namespace faifo::kitchensink
