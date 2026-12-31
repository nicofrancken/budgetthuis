import Observation

/// What `MobileUsageView` needs from its view model: the state to draw and the actions to send. The state is the only
/// thing that drives what the view shows, so it is the only thing the view reads. The view is generic over this protocol,
/// so it keeps the concrete type, and a test can give it a view model that is in any state without loading anything.
@MainActor
protocol MobileUsageViewModeling: AnyObject, Observable {
    var state: MobileUsageState { get }

    func perform(_ action: MobileUsageAction) async
}
