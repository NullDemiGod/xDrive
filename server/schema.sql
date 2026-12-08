DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS trips;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    user_role TEXT NOT NULL CHECK (user_role IN ('driver', 'passenger')),
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL
);

CREATE TABLE trips (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    driver_id BIGINT NOT NULL,
    departure TEXT NOT NULL,
    destination TEXT NOT NULL,
    departs_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL,
    seats_left INT NOT NULL CHECK (seats_left >= 0),
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    
    CONSTRAINT fk_trip_users FOREIGN KEY (driver_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE bookings (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trip_id BIGINT NOT NULL,
    passenger_id BIGINT NOT NULL,
    message TEXT CHECK (length(message) <= 500),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('refused', 'pending', 'accepted')),
    created_at TIMESTAMPTZ DEFAULT now() NOT NULL,

    CONSTRAINT fk_bookings_users FOREIGN KEY (passenger_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_bookings_trips FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE,
    CONSTRAINT unique_booking UNIQUE (trip_id, passenger_id)
);
