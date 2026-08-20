#ifndef COLLISIONCHECKER_H
#define COLLISIONCHECKER_H

#include <memory>
#include <vector>
#include <Eigen/Dense>
#include "common/ParamManager.h"

class BaseCollisionChecker;
using CCPtr = std::shared_ptr<BaseCollisionChecker>;

class BaseCollisionChecker : public std::enable_shared_from_this<BaseCollisionChecker> {
public:
    explicit BaseCollisionChecker(const ParamPtr& pm) : pm_(pm) {}
    virtual ~BaseCollisionChecker() = default;

    virtual bool isCollision(const std::vector<Eigen::VectorXd>& trajectory) const = 0;

    CCPtr getSharedPtr() { return shared_from_this(); }

protected:
    ParamPtr pm_;
};

#define DECLARE_PIMPL_CLASS(ClassName, Namespace) \
namespace Namespace { \
    class ClassName : public BaseCollisionChecker { \
    public: \
        explicit ClassName(const ParamPtr &pm); \
        ~ClassName(); \
        bool isCollision(const std::vector<Eigen::VectorXd> &trajectory) const override; \
    private: \
        struct Impl; \
        std::unique_ptr<Impl> pimpl_; \
    }; \
}

// occupancy::OccupancyMap is implemented locally; the rest by lib/collision/lib/.
DECLARE_PIMPL_CLASS(OccupancyMap, occupancy)
DECLARE_PIMPL_CLASS(OctreeCollisionChecker, octree)
DECLARE_PIMPL_CLASS(QuadtreeCollisionChecker, quadtree)
DECLARE_PIMPL_CLASS(VampCollisionChecker, vamp)


#undef DECLARE_PIMPL_CLASS

#endif // COLLISIONCHECKER_H