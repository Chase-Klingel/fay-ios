//
//  DefaultAppointmentService.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

actor DefaultAppointmentService: AppointmentService {

    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func fetchAppointments(token: String) async throws -> [Appointment] {
        let response: AppointmentsResponse = try await client.request(.appointments(token: token))
        return response.appointments
    }
}
